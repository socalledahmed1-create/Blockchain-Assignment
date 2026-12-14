// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BridgeToken, SourceBridge, DestinationBridge} from "../src/CustomBridge.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
    function envAddress(string calldata name) external view returns (address);
}

/// @notice Dono sides deploy karta hai. .env mein OWNER_1 rakho,
///         wahi authorized relayer banta hai (backend wala role).
///         Asal do-chain setup mein source aur destination alag networks
///         par deploy honge; demo ke liye ek hi chain par dono sides hain.
contract DeployCustomBridge {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run()
        external
        returns (
            BridgeToken sourceToken,
            BridgeToken destToken,
            SourceBridge sourceBridge,
            DestinationBridge destBridge
        )
    {
        address relayer = vm.envAddress("OWNER_1");
        vm.startBroadcast();
        sourceToken = new BridgeToken();
        destToken = new BridgeToken();
        sourceBridge = new SourceBridge(address(sourceToken));
        destBridge = new DestinationBridge(address(destToken), relayer);
        sourceToken.setBridge(address(sourceBridge));
        destToken.setBridge(address(destBridge));
        vm.stopBroadcast();
    }
}
