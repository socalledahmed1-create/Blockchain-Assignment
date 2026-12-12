// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title CounterV1 (Assignment 16) - Ahmed Raza
/// @notice UUPS implementation V1. Proxy ke peeche chalti hai, is liye
///         constructor ki jagah initialize() istemal hota hai, aur upgrade
///         ka function bhi implementation ke andar hi hota hai (UUPS).
contract CounterV1 {
    // ERC-1967 implementation slot
    bytes32 internal constant IMPLEMENTATION_SLOT =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    uint256 public value; // slot 0
    address public owner; // slot 1
    bool public initialized; // slot 2

    event Initialized(address indexed owner, uint256 value);
    event ValueSet(uint256 value);
    event Upgraded(address indexed newImplementation);

    error AlreadyInitialized();
    error NotOwner();
    error NotProxy();
    error InvalidImplementation();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    /// @notice Proxy banate waqt ek dafa call hota hai.
    function initialize(address owner_, uint256 initialValue) external {
        if (initialized) revert AlreadyInitialized();
        if (owner_ == address(0)) revert InvalidImplementation();
        initialized = true;
        owner = owner_;
        value = initialValue;
        emit Initialized(owner_, initialValue);
    }

    function setValue(uint256 newValue) external onlyOwner {
        value = newValue;
        emit ValueSet(newValue);
    }

    function getValue() external view returns (uint256) {
        return value;
    }

    /// @notice UUPS pehchan: ye batata hai ke contract UUPS upgradeable hai.
    function proxiableUUID() external pure returns (bytes32) {
        return IMPLEMENTATION_SLOT;
    }

    /// @notice Sirf owner, aur sirf proxy ke zariye, upgrade kar sakta hai.
    function upgradeTo(address newImplementation) external onlyOwner {
        _requireProxy();
        if (newImplementation == address(0)) revert InvalidImplementation();
        // Nayi implementation bhi UUPS honi chahiye.
        bytes32 uuid = CounterV1(newImplementation).proxiableUUID();
        if (uuid != IMPLEMENTATION_SLOT) revert InvalidImplementation();
        assembly {
            sstore(IMPLEMENTATION_SLOT, newImplementation)
        }
        emit Upgraded(newImplementation);
    }

    function _requireProxy() internal view {
        address current;
        assembly {
            current := sload(IMPLEMENTATION_SLOT)
        }
        // Agar implementation slot khali hai to ye call proxy se nahi aayi.
        if (current == address(0)) revert NotProxy();
    }
}

/// @title CounterV2 (Assignment 16) - Ahmed Raza
/// @notice V2 purani storage layout wohi rakhti hai aur naya function
///         increment() add karti hai.
contract CounterV2 is CounterV1 {
    event Incremented(uint256 value);

    function increment() external onlyOwner returns (uint256) {
        value += 1;
        emit Incremented(value);
        return value;
    }

    function version() external pure returns (uint256) {
        return 2;
    }
}
