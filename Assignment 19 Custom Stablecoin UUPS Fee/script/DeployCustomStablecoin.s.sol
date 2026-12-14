// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MockCollateral, MockPriceFeed, AhmedUSD, StablecoinEngineV1} from "../src/CustomStablecoin.sol";
import {ERC1967Proxy} from "../src/ERC1967Proxy.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
    function envAddress(string calldata name) external view returns (address);
}

/// @notice V1 engine proxy ke peeche deploy karta hai.
///         .env mein OWNER_1 (owner + treasury) rakho.
contract DeployCustomStablecoin {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run()
        external
        returns (ERC1967Proxy proxy, MockCollateral collateral, MockPriceFeed feed, AhmedUSD usd)
    {
        address owner = vm.envAddress("OWNER_1");
        vm.startBroadcast();
        collateral = new MockCollateral();
        feed = new MockPriceFeed(2000e8);
        usd = new AhmedUSD();
        StablecoinEngineV1 implementationV1 = new StablecoinEngineV1();
        bytes memory initData = abi.encodeWithSignature(
            "initialize(address,address,address,address,address)",
            owner,
            address(collateral),
            address(feed),
            address(usd),
            owner // treasury bhi filhal tumhara apna address
        );
        proxy = new ERC1967Proxy(address(implementationV1), initData);
        usd.setEngine(address(proxy));
        vm.stopBroadcast();
    }
}
