// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BridgeToken, SourceBridge, DestinationBridge} from "../src/CustomBridge.sol";

interface Vm {
    function prank(address sender) external;
    function expectRevert() external;
}

/// @notice Dono chains local simulate hoti hain: source token+bridge alag,
///         destination token+bridge alag, darmiyan mein relayer (backend).
contract CustomBridgeTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    BridgeToken internal sourceToken;
    BridgeToken internal destToken;
    SourceBridge internal sourceBridge;
    DestinationBridge internal destBridge;
    address internal sender = address(0x5E4DE2);
    address internal recipient = address(0x12EC1);
    address internal relayer = address(0x12E1A);
    address internal stranger = address(0xB0B);

    function setUp() public {
        sourceToken = new BridgeToken();
        destToken = new BridgeToken();
        sourceBridge = new SourceBridge(address(sourceToken));
        destBridge = new DestinationBridge(address(destToken), relayer);
        sourceToken.setBridge(address(sourceBridge));
        destToken.setBridge(address(destBridge));
        vm.prank(sender);
        sourceToken.faucet(100 ether);
        vm.prank(sender);
        sourceToken.approve(address(sourceBridge), 100 ether);
    }

    function _burn() internal returns (bytes32 transferId) {
        vm.prank(sender);
        transferId = sourceBridge.burnForBridge(30 ether, 11155111, recipient);
    }

    function testBurnOnSource() public {
        bytes32 transferId = _burn();
        require(transferId != bytes32(0), "transfer ID mila");
        require(sourceToken.balanceOf(sender) == 70 ether, "source par 70 reh gaye");
        require(sourceToken.totalSupply() == 70 ether, "30 burn hue");
        require(sourceBridge.transferInitiated(transferId), "transfer record hua");
        require(destToken.balanceOf(recipient) == 0, "destination par abhi kuch nahi");
    }

    function testRelayerMintsMatchingAmount() public {
        bytes32 transferId = _burn();
        vm.prank(relayer);
        destBridge.mintFromBridge(transferId, recipient, 30 ether);
        require(destToken.balanceOf(recipient) == 30 ether, "destination par 30 mint hue");
        require(destBridge.processedTransfers(transferId), "processed mark hua");
    }

    function testEachTransferIdIsUnique() public {
        bytes32 first = _burn();
        bytes32 second = _burn();
        require(first != second, "har transfer ka ID alag");
        require(sourceToken.balanceOf(sender) == 40 ether, "do burn ke baad 40");
    }

    function testReplayReverts() public {
        bytes32 transferId = _burn();
        vm.prank(relayer);
        destBridge.mintFromBridge(transferId, recipient, 30 ether);
        vm.prank(relayer);
        vm.expectRevert(); // wahi ID dobara: replay
        destBridge.mintFromBridge(transferId, recipient, 30 ether);
        require(destToken.balanceOf(recipient) == 30 ether, "dobara mint nahi hua");
    }

    function testNonRelayerCannotMint() public {
        bytes32 transferId = _burn();
        vm.prank(stranger);
        vm.expectRevert();
        destBridge.mintFromBridge(transferId, recipient, 30 ether);
        require(destToken.balanceOf(recipient) == 0, "ghair-authorized mint nahi hua");
    }

    function testZeroAmountBurnReverts() public {
        vm.prank(sender);
        vm.expectRevert();
        sourceBridge.burnForBridge(0, 11155111, recipient);
    }
}
