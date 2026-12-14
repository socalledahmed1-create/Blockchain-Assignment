// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BridgeToken, MockCCIPRouter, SourceBridge, DestinationBridge} from "../src/CCIPBridge.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Local/Sepolia demo deployment: mock router, dono sides ke tokens
///         aur bridges ek hi chain par, taake flow dikhaya ja sake.
///         Asal CCIP testnet route README mein alag se samjhaya gaya hai.
contract DeployCCIPBridge {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run()
        external
        returns (
            MockCCIPRouter router,
            BridgeToken sourceToken,
            BridgeToken destToken,
            SourceBridge sourceBridge,
            DestinationBridge destBridge
        )
    {
        vm.startBroadcast();
        router = new MockCCIPRouter();
        sourceToken = new BridgeToken();
        destToken = new BridgeToken();
        sourceBridge = new SourceBridge(address(sourceToken), address(router));
        destBridge = new DestinationBridge(address(destToken), address(router));
        sourceToken.setBridge(address(sourceBridge));
        destToken.setBridge(address(destBridge));
        vm.stopBroadcast();
    }
}
