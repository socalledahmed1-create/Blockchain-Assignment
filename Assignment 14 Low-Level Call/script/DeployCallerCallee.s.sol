// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Caller, Callee} from "../src/CallerCallee.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployCallerCallee {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (Caller caller, Callee callee) {
        vm.startBroadcast();
        callee = new Callee();
        caller = new Caller();
        vm.stopBroadcast();
    }
}
