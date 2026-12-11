// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {AhmedToken} from "../src/AhmedToken.sol";
import {AhmedNFT} from "../src/AhmedNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";

contract DeployNFTMarketplace is Script {
    uint256 public constant INITIAL_SUPPLY = 1000;

    function run() external returns (AhmedToken, AhmedNFT, NFTMarketplace) {
        vm.startBroadcast();
        AhmedToken token = new AhmedToken(INITIAL_SUPPLY);
        AhmedNFT nft = new AhmedNFT();
        NFTMarketplace marketplace = new NFTMarketplace(address(token), address(nft));
        vm.stopBroadcast();
        return (token, nft, marketplace);
    }
}
