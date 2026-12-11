// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Assignment 8: Foundry development, testing aur deployment
// Chhota contract jisay build, test, Anvil deploy aur Cast se check karenge
contract FoundryDemo {
    address public owner;
    uint256 public myNumber;

    event NumberUpdated(address indexed user, uint256 oldNumber, uint256 newNumber);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Sirf owner number badal sakta hai");
        _;
    }

    function setNumber(uint256 _number) public onlyOwner {
        uint256 oldNumber = myNumber;
        myNumber = _number;
        emit NumberUpdated(msg.sender, oldNumber, _number);
    }

    function getNumber() public view returns (uint256) {
        return myNumber;
    }
}