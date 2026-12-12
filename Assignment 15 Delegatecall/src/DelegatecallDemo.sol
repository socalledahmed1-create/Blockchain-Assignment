// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Logic (Assignment 15) - Ahmed Raza
/// @notice Contract B: is ka code delegatecall se A ke andar chalta hai.
///         Storage layout A jaisa hi rakha gaya hai, ye zaroori hai.
contract Logic {
    // forge-lint: disable-next-line(uninitialized-state)
    uint256 public value; // slot 0
    // forge-lint: disable-next-line(uninitialized-state)
    address public lastSender; // slot 1

    event ValueSet(address indexed sender, uint256 value);

    function setValue(uint256 newValue) external returns (uint256) {
        value = newValue;
        lastSender = msg.sender;
        emit ValueSet(msg.sender, newValue);
        return newValue;
    }

    function alwaysFails() external pure {
        revert("Logic: jaan boojh kar fail");
    }
}

/// @title ProxyA (Assignment 15) - Ahmed Raza
/// @notice Contract A: B ka code apni storage par chalata hai.
///         Layout bilkul B jaisa: slot 0 value, slot 1 lastSender.
contract ProxyA {
    // forge-lint: disable-next-line(uninitialized-state)
    uint256 public value; // slot 0
    // forge-lint: disable-next-line(uninitialized-state)
    address public lastSender; // slot 1

    address public immutable logic;

    event DelegateCallMade(bool success, bytes returnData);

    constructor(address logicAddress) {
        require(logicAddress != address(0), "logic zero address");
        logic = logicAddress;
    }

    /// @notice Logic.setValue ko delegatecall se chalata hai.
    ///         Value A ki storage mein likhi jayegi, B ki nahi,
    ///         aur msg.sender asal bulane wala hi rahega.
    // forge-lint: disable-next-item(controlled-delegatecall, reentrancy-events)
    function delegateSetValue(uint256 newValue)
        external
        returns (bool success, uint256 returnedValue)
    {
        bytes memory payload = abi.encodeWithSignature("setValue(uint256)", newValue);
        bytes memory returnData;
        (success, returnData) = logic.delegatecall(payload);
        emit DelegateCallMade(success, returnData);
        if (success && returnData.length >= 32) {
            returnedValue = abi.decode(returnData, (uint256));
        }
    }

    /// @notice Failing function delegatecall se: success false, A revert nahi hota.
    // forge-lint: disable-next-item(controlled-delegatecall, reentrancy-events)
    function delegateFailing() external returns (bool success, bytes memory returnData) {
        bytes memory payload = abi.encodeWithSignature("alwaysFails()");
        (success, returnData) = logic.delegatecall(payload);
        emit DelegateCallMade(success, returnData);
    }
}
