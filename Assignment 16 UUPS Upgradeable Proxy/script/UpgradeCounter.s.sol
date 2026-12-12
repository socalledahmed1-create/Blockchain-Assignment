// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {CounterV1, CounterV2} from "../src/Counter.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
    function envAddress(string calldata name) external view returns (address);
}

/// @notice V2 deploy kar ke proxy ko upgrade karta hai.
///         .env mein PROXY_ADDRESS deploy ke baad wala proxy address rakho.
contract UpgradeCounter {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (CounterV2 implementationV2) {
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");
        vm.startBroadcast();
        implementationV2 = new CounterV2();
        CounterV1(proxyAddress).upgradeTo(address(implementationV2));
        vm.stopBroadcast();
    }
}
