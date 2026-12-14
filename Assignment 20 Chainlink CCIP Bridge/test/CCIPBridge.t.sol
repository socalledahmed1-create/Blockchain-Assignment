// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BridgeToken, MockCCIPRouter, SourceBridge, DestinationBridge} from "../src/CCIPBridge.sol";

interface Vm {
    function prank(address sender) external;
    function expectRevert() external;
}

/// @notice Dono "chains" local simulate hoti hain: source token+bridge alag,
///         destination token+bridge alag, darmiyan mein mock CCIP router.
contract CCIPBridgeTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    uint64 internal constant DEST_CHAIN_SELECTOR = 12345; // demo value, asal selector CCIP directory se lo

    BridgeToken internal sourceToken;
    BridgeToken internal destToken;
    MockCCIPRouter internal router;
    SourceBridge internal sourceBridge;
    DestinationBridge internal destBridge;
    address internal sender = address(0x5E4DE2);
    address internal recipient = address(0x12EC1);

    function setUp() public {
        router = new MockCCIPRouter();
        sourceToken = new BridgeToken();
        destToken = new BridgeToken();
        sourceBridge = new SourceBridge(address(sourceToken), address(router));
        destBridge = new DestinationBridge(address(destToken), address(router));
        sourceToken.setBridge(address(sourceBridge));
        destToken.setBridge(address(destBridge));
        vm.prank(sender);
        sourceToken.faucet(100 ether);
        vm.prank(sender);
        sourceToken.approve(address(sourceBridge), 100 ether);
    }

    function _send() internal returns (bytes32 messageId) {
        vm.prank(sender);
        messageId = sourceBridge.sendTokens(DEST_CHAIN_SELECTOR, address(destBridge), recipient, 25 ether);
    }

    function testSendBurnsSourceTokens() public {
        _send();
        require(sourceToken.balanceOf(sender) == 75 ether, "source par 75 reh gaye");
        require(sourceToken.totalSupply() == 75 ether, "25 burn hue");
        require(destToken.balanceOf(recipient) == 0, "destination par abhi kuch nahi");
    }

    function testMessageIdIsRecorded() public {
        bytes32 messageId = _send();
        require(messageId != bytes32(0), "message ID mila");
        (uint64 selector,, address msgRecipient, uint256 amount, bool delivered) = router.messages(messageId);
        require(selector == DEST_CHAIN_SELECTOR, "destination chain sahi");
        require(msgRecipient == recipient, "recipient sahi");
        require(amount == 25 ether, "amount sahi");
        require(!delivered, "abhi deliver nahi hua");
    }

    function testDeliverMintsOnDestination() public {
        bytes32 messageId = _send();
        router.deliver(messageId); // asal CCIP mein Chainlink ye karta hai
        require(destToken.balanceOf(recipient) == 25 ether, "destination par 25 mint hue");
        require(destBridge.processedMessages(messageId), "message processed mark hua");
        (,,,, bool delivered) = router.messages(messageId);
        require(delivered, "router par delivered mark hua");
    }

    function testFullTraceSourceToDestination() public {
        uint256 sourceBefore = sourceToken.balanceOf(sender);
        bytes32 messageId = _send();
        router.deliver(messageId);
        // Source se 25 kam, destination par recipient ko 25 zyada: trace mukammal.
        require(sourceToken.balanceOf(sender) == sourceBefore - 25 ether, "source trace");
        require(destToken.balanceOf(recipient) == 25 ether, "destination trace");
        require(messageId != bytes32(0), "message ID trace ka darmiyani link hai");
    }

    function testCannotDeliverTwice() public {
        bytes32 messageId = _send();
        router.deliver(messageId);
        vm.expectRevert();
        router.deliver(messageId);
        require(destToken.balanceOf(recipient) == 25 ether, "dobara mint nahi hua");
    }

    function testOnlyRouterCanCallCcipReceive() public {
        vm.prank(sender);
        vm.expectRevert();
        destBridge.ccipReceive(bytes32(uint256(123)), recipient, 1000 ether);
        require(destToken.balanceOf(recipient) == 0, "nakli message se mint nahi hua");
    }
}
