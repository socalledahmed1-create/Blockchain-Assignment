// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MockCollateral, MockPriceFeed, AhmedUSD, StablecoinEngine} from "../src/Stablecoin.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Mock collateral, mock price feed ($2000), aUSD aur engine deploy
///         karta hai aur engine ko aUSD ka minter bana deta hai.
contract DeployStablecoin {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run()
        external
        returns (MockCollateral collateral, MockPriceFeed feed, AhmedUSD usd, StablecoinEngine engine)
    {
        vm.startBroadcast();
        collateral = new MockCollateral();
        feed = new MockPriceFeed(2000e8);
        usd = new AhmedUSD();
        engine = new StablecoinEngine(address(collateral), address(feed), address(usd));
        usd.setEngine(address(engine));
        vm.stopBroadcast();
    }
}
