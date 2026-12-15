// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Assignment 2: Solidity programming
// Ye contract ek number store karta hai aur change honay par event bhejta hai
contract SimpleStorage {
    uint256 public myNumber;

    event NumberUpdated(address indexed user, uint256 oldNumber, uint256 newNumber);

    function setNumber(uint256 _number) public {
        uint256 oldNumber = myNumber;
        myNumber = _number;
        emit NumberUpdated(msg.sender, oldNumber, _number);
    }

    function getNumber() public view returns (uint256) {
        return myNumber;
    }
}