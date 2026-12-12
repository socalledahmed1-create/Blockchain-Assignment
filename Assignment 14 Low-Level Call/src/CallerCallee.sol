// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Callee (Assignment 14) - Ahmed Raza
/// @notice Woh contract jisay low-level call() se bulaya jata hai.
contract Callee {
    uint256 public storedValue;
    address public lastCaller;

    event ValueSet(address indexed caller, uint256 value);

    /// @notice Value store karta hai aur us ka double wapas bhejta hai.
    function setValue(uint256 value) external returns (uint256) {
        storedValue = value;
        lastCaller = msg.sender;
        emit ValueSet(msg.sender, value);
        return value * 2;
    }

    /// @notice Hamesha fail hota hai, taake success flag false dekh saken.
    function alwaysFails() external pure returns (uint256) {
        revert("Callee: jaan boojh kar fail");
    }
}

/// @title Caller (Assignment 14) - Ahmed Raza
/// @notice Contract A jo contract B ko low-level call() se bulata hai.
contract Caller {
    event CallMade(address indexed target, bool success, bytes returnData);

    /// @notice B.setValue(value) ko call() se bulata hai.
    /// @return success call kamyab hui ya nahi
    /// @return returnedValue B ne jo value wapas bheji (fail par 0)
    // forge-lint: disable-next-item(reentrancy-events, missing-zero-check)
    function callSetValue(address target, uint256 value)
        external
        returns (bool success, uint256 returnedValue)
    {
        bytes memory payload = abi.encodeWithSignature("setValue(uint256)", value);
        bytes memory returnData;
        (success, returnData) = target.call(payload);
        emit CallMade(target, success, returnData);
        if (success && returnData.length >= 32) {
            returnedValue = abi.decode(returnData, (uint256));
        }
    }

    /// @notice B.alwaysFails() ko call() se bulata hai: success false aayega,
    ///         lekin Caller revert nahi hoga, yahi call() ki khaasiyat hai.
    // forge-lint: disable-next-item(reentrancy-events, missing-zero-check)
    function callFailing(address target)
        external
        returns (bool success, bytes memory returnData)
    {
        bytes memory payload = abi.encodeWithSignature("alwaysFails()");
        (success, returnData) = target.call(payload);
        emit CallMade(target, success, returnData);
    }

    /// @notice Kisi bhi function ko naam aur value ke saath call karo.
    // forge-lint: disable-next-item(reentrancy-events, missing-zero-check)
    function callAny(address target, bytes calldata payload)
        external
        returns (bool success, bytes memory returnData)
    {
        (success, returnData) = target.call(payload);
        emit CallMade(target, success, returnData);
    }
}
