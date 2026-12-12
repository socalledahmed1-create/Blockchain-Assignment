// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Lottery} from "../src/Lottery.sol";
import {MockUSDC, MockVRFCoordinator} from "../src/Mocks.sol";

interface Vm {
    function prank(address sender) external;
    function warp(uint256 timestamp) external;
    function expectRevert() external;
}

contract LotteryTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MockUSDC internal usdc;
    MockVRFCoordinator internal coordinator;
    Lottery internal lottery;

    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    uint256 internal constant FEE = 1_000_000; // 1 USDC (6 decimals)
    uint256 internal constant INTERVAL = 60;

    function setUp() public {
        usdc = new MockUSDC();
        coordinator = new MockVRFCoordinator();
        lottery = new Lottery(
            address(usdc), address(coordinator), bytes32(uint256(1)), 1, FEE, INTERVAL
        );
        usdc.mint(alice, 10 * FEE);
        usdc.mint(bob, 10 * FEE);
    }

    function _enter(address player) internal {
        vm.prank(player);
        usdc.approve(address(lottery), FEE);
        vm.prank(player);
        lottery.enterLottery();
    }

    function testEnterPaysFeeAndRecordsPlayer() public {
        _enter(alice);
        require(lottery.getPlayersCount() == 1, "one player");
        require(lottery.getPlayer(0) == alice, "alice recorded");
        require(usdc.balanceOf(address(lottery)) == FEE, "pot holds fee");
        require(usdc.balanceOf(alice) == 9 * FEE, "alice paid");
    }

    function testCheckUpkeepFalseBeforeInterval() public {
        _enter(alice);
        (bool needed,) = lottery.checkUpkeep("");
        require(!needed, "too early");
    }

    function testDrawPaysWinnerAndOpensNextRound() public {
        _enter(alice);
        _enter(bob);
        vm.warp(block.timestamp + INTERVAL + 1);

        (bool needed,) = lottery.checkUpkeep("");
        require(needed, "upkeep needed");

        lottery.performUpkeep("");
        uint256 requestId = lottery.pendingRequestId();
        require(requestId == 1, "first request");

        // randomWord 1 -> winnerIndex 1 -> bob wins the 2 USDC pot
        coordinator.fulfill(requestId, 1);

        require(lottery.recentWinner() == bob, "bob won");
        require(usdc.balanceOf(bob) == 11 * FEE, "bob got pot");
        require(usdc.balanceOf(address(lottery)) == 0, "pot empty");
        require(lottery.getPlayersCount() == 0, "players cleared");
        require(lottery.round() == 2, "next round open");
        require(uint256(lottery.state()) == 0, "state open again");
    }

    function testCannotEnterWhileCalculating() public {
        _enter(alice);
        vm.warp(block.timestamp + INTERVAL + 1);
        lottery.performUpkeep("");
        vm.prank(bob);
        usdc.approve(address(lottery), FEE);
        vm.prank(bob);
        vm.expectRevert();
        lottery.enterLottery();
    }

    function testOnlyCoordinatorCanFulfill() public {
        _enter(alice);
        uint256[] memory words = new uint256[](1);
        words[0] = 0;
        vm.expectRevert();
        lottery.rawFulfillRandomWords(1, words);
    }
}
