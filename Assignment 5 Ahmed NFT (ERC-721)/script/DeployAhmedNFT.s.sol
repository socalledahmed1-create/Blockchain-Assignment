// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {AhmedNFT} from "../src/AhmedNFT.sol";

contract DeployAhmedNFT is Script {
    function run() external returns (AhmedNFT) {
        vm.startBroadcast();
        AhmedNFT nft = new AhmedNFT();
        vm.stopBroadcast();
        return nft;
    }
}
