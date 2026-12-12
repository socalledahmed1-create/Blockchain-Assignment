// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AhmedDollar} from "../src/AhmedDollar.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployAhmedDollar {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (AhmedDollar token) {
        vm.startBroadcast();
        token = new AhmedDollar(1_000_000_000); // 1000 AUSD deployer ko
        vm.stopBroadcast();
    }
}
