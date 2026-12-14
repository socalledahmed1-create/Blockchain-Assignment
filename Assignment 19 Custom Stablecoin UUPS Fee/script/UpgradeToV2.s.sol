// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {StablecoinEngineV1, StablecoinEngineV2} from "../src/CustomStablecoin.sol";

interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
    function envAddress(string calldata name) external view returns (address);
}

/// @notice Engine ko V2 par upgrade karta hai ($1 minting fee on).
///         .env mein PROXY_ADDRESS rakho. Owner wali key se chalao.
contract UpgradeToV2 {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (StablecoinEngineV2 implementationV2) {
        address proxy = vm.envAddress("PROXY_ADDRESS");
        vm.startBroadcast();
        implementationV2 = new StablecoinEngineV2();
        StablecoinEngineV1(proxy).upgradeTo(address(implementationV2));
        vm.stopBroadcast();
    }
}
