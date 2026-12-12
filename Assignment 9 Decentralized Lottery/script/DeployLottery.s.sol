// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Lottery} from "../src/Lottery.sol";

interface Vm {
    function envUint(string calldata name) external view returns (uint256);
    function startBroadcast() external;
    function stopBroadcast() external;
}

/// @notice Sepolia deployment. Set VRF_SUBSCRIPTION_ID in your local .env first.
///         Sepolia addresses (verify on docs.chain.link before deploying):
///         USDC 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238
///         VRF Coordinator 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B
contract DeployLottery {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    address internal constant SEPOLIA_USDC = 0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238;
    address internal constant SEPOLIA_VRF_COORDINATOR = 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B;
    bytes32 internal constant SEPOLIA_KEY_HASH =
        0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae;

    function run() external returns (Lottery lottery) {
        uint256 subscriptionId = vm.envUint("VRF_SUBSCRIPTION_ID");
        vm.startBroadcast();
        lottery = new Lottery(
            SEPOLIA_USDC,
            SEPOLIA_VRF_COORDINATOR,
            SEPOLIA_KEY_HASH,
            subscriptionId,
            1_000_000, // entry fee: 1 test USDC
            300 // round length: 5 minutes
        );
        vm.stopBroadcast();
    }
}
