// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {WETH} from "../src/WETH.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice WETH contract deploy karta hai.
contract DeployWETH {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (WETH weth) {
        vm.startBroadcast();
        weth = new WETH();
        vm.stopBroadcast();
    }
}
