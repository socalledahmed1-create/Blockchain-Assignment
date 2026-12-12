// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AhmedDollar} from "../src/AhmedDollar.sol";

interface Vm {
    function prank(address sender) external;
    function warp(uint256 timestamp) external;
    function expectRevert() external;
    function sign(uint256 privateKey, bytes32 digest)
        external
        pure
        returns (uint8 v, bytes32 r, bytes32 s);
    function addr(uint256 privateKey) external pure returns (address);
}

contract AhmedDollarTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    AhmedDollar internal token;
    uint256 internal holderKey = 0xA11CE;
    address internal holder;
    address internal recipient = address(0xB0B);
    address internal relayer;
    uint256 internal constant VALUE = 10_000_000; // 10 AUSD (6 decimals)

    function setUp() public {
        holder = vm.addr(holderKey);
        relayer = address(0x1234);
        token = new AhmedDollar(1_000_000_000); // deployer ko 1000 AUSD
        token.transfer(holder, 100_000_000); // holder ko 100 AUSD
    }

    function _sign(bytes32 nonce, uint256 validAfter, uint256 validBefore)
        internal
        view
        returns (uint8 v, bytes32 r, bytes32 s)
    {
        bytes32 digest =
            token.getDigest(holder, recipient, VALUE, validAfter, validBefore, nonce);
        return vm.sign(holderKey, digest);
    }

    function testRelayerSubmitsAndHolderPays() public {
        bytes32 nonce = keccak256("nonce-1");
        (uint8 v, bytes32 r, bytes32 s) = _sign(nonce, 0, block.timestamp + 1 hours);

        // Dusra wallet (relayer) submit karta hai, gas usi ki lagti hai.
        vm.prank(relayer);
        token.transferWithAuthorization(
            holder, recipient, VALUE, 0, block.timestamp + 1 hours, nonce, v, r, s
        );

        require(token.balanceOf(recipient) == VALUE, "recipient got paid");
        require(token.balanceOf(holder) == 100_000_000 - VALUE, "holder paid");
        require(token.authorizationState(holder, nonce), "nonce used");
    }

    function testAuthorizationWorksOnlyOnce() public {
        bytes32 nonce = keccak256("nonce-2");
        uint256 validBefore = block.timestamp + 1 hours;
        (uint8 v, bytes32 r, bytes32 s) = _sign(nonce, 0, validBefore);

        token.transferWithAuthorization(holder, recipient, VALUE, 0, validBefore, nonce, v, r, s);

        // Wahi signature dobara: replay fail hona chahiye.
        vm.expectRevert();
        token.transferWithAuthorization(holder, recipient, VALUE, 0, validBefore, nonce, v, r, s);
    }

    function testExpiredAuthorizationReverts() public {
        bytes32 nonce = keccak256("nonce-3");
        // forge-lint: disable-next-line(environment-read-across-mutation)
        uint256 validBefore = block.timestamp + 60;
        (uint8 v, bytes32 r, bytes32 s) = _sign(nonce, 0, validBefore);

        vm.warp(validBefore + 1); // validity window guzar gaya
        vm.expectRevert();
        token.transferWithAuthorization(holder, recipient, VALUE, 0, validBefore, nonce, v, r, s);
    }

    function testNotYetValidReverts() public {
        bytes32 nonce = keccak256("nonce-4");
        uint256 validAfter = block.timestamp + 1 hours;
        uint256 validBefore = block.timestamp + 2 hours;
        (uint8 v, bytes32 r, bytes32 s) = _sign(nonce, validAfter, validBefore);

        vm.expectRevert();
        token.transferWithAuthorization(
            holder, recipient, VALUE, validAfter, validBefore, nonce, v, r, s
        );
    }

    function testTamperedAmountReverts() public {
        bytes32 nonce = keccak256("nonce-5");
        uint256 validBefore = block.timestamp + 1 hours;
        (uint8 v, bytes32 r, bytes32 s) = _sign(nonce, 0, validBefore);

        // Relayer amount barha de to signature match nahi karegi.
        vm.prank(relayer);
        vm.expectRevert();
        token.transferWithAuthorization(
            holder, recipient, VALUE * 2, 0, validBefore, nonce, v, r, s
        );
    }
}
