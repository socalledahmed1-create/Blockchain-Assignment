// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Logic, ProxyA} from "../src/DelegatecallDemo.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployDelegatecallDemo {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (Logic logic, ProxyA proxyA) {
        vm.startBroadcast();
        logic = new Logic();
        proxyA = new ProxyA(address(logic));
        vm.stopBroadcast();
    }
}
