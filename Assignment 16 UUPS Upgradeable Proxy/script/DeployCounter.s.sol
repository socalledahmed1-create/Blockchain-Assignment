// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {CounterV1} from "../src/Counter.sol";
import {ERC1967Proxy} from "../src/ERC1967Proxy.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
    function envAddress(string calldata name) external view returns (address);
}

/// @notice V1 implementation aur proxy deploy karta hai.
///         .env mein ACCOUNT_ADDRESS apna public Sepolia address rakho.
contract DeployCounter {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (ERC1967Proxy proxy, CounterV1 implementation) {
        address owner = vm.envAddress("ACCOUNT_ADDRESS");
        vm.startBroadcast();
        implementation = new CounterV1();
        bytes memory initData =
            abi.encodeWithSignature("initialize(address,uint256)", owner, 10);
        proxy = new ERC1967Proxy(address(implementation), initData);
        vm.stopBroadcast();
    }
}
