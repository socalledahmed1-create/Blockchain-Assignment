// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {FoundryDemo} from "../src/FoundryDemo.sol";

contract DeployFoundryDemo is Script {
    function run() external returns (FoundryDemo) {
        vm.startBroadcast();
        FoundryDemo demo = new FoundryDemo();
        vm.stopBroadcast();
        return demo;
    }
}
