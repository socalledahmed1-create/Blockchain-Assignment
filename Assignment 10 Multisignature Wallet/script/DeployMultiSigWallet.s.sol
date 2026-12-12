// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MultiSigWallet} from "../src/MultiSigWallet.sol";

interface Vm {
    function envAddress(string calldata name) external view returns (address);
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment. .env mein OWNER_1, OWNER_2 aur OWNER_3 ke
///         public addresses rakho. Required approvals 2 hain.
contract DeployMultiSigWallet {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (MultiSigWallet wallet) {
        address[] memory owners = new address[](3);
        owners[0] = vm.envAddress("OWNER_1");
        owners[1] = vm.envAddress("OWNER_2");
        owners[2] = vm.envAddress("OWNER_3");
        vm.startBroadcast();
        wallet = new MultiSigWallet(owners, 2);
        vm.stopBroadcast();
    }
}
