// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {AhmedToken} from "../src/AhmedToken.sol";

contract DeployAhmedToken is Script {
    uint256 public constant INITIAL_SUPPLY = 1000;

    function run() external returns (AhmedToken) {
        vm.startBroadcast();
        AhmedToken token = new AhmedToken(INITIAL_SUPPLY);
        vm.stopBroadcast();
        return token;
    }
}
