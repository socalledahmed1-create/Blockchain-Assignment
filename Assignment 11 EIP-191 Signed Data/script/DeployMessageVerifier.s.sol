// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MessageVerifier} from "../src/MessageVerifier.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment.
contract DeployMessageVerifier {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (MessageVerifier verifier) {
        vm.startBroadcast();
        verifier = new MessageVerifier();
        vm.stopBroadcast();
    }
}
