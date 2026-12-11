// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {MarketplaceFactory} from "../src/MarketplaceFactory.sol";

contract DeployMarketplaceFactory is Script {
    uint256 public constant INITIAL_SUPPLY = 1000;

    function run()
        external
        returns (
            MarketplaceFactory factory,
            address tokenAddress,
            address nftAddress,
            address marketplaceAddress
        )
    {
        vm.startBroadcast();
        factory = new MarketplaceFactory();
        (tokenAddress, nftAddress, marketplaceAddress) =
            factory.createMarketplace(INITIAL_SUPPLY);
        vm.stopBroadcast();
        return (factory, tokenAddress, nftAddress, marketplaceAddress);
    }
}
