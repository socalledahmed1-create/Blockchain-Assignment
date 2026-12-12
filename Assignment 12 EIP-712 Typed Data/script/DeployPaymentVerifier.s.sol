// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {PaymentVerifier} from "../src/PaymentVerifier.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment. Domain separator deploy ke waqt chain ID
///         (Sepolia = 11155111) aur is contract ke address se banta hai.
contract DeployPaymentVerifier {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (PaymentVerifier verifier) {
        vm.startBroadcast();
        verifier = new PaymentVerifier();
        vm.stopBroadcast();
    }
}
