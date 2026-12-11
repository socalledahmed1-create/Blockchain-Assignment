// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Assignment 7: Factory contract
// Ahmed Token - factory se deploy honay wala ERC-20 token
contract AhmedToken {
    string public name = "Ahmed Token";
    string public symbol = "AHD";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(uint256 initialSupply, address recipient) {
        require(recipient != address(0), "Recipient zero address nahi ho sakta");
        totalSupply = initialSupply * 10 ** decimals;
        balanceOf[recipient] = totalSupply;
        emit Transfer(address(0), recipient, totalSupply);
    }

    // forge-lint: disable-next-item(missing-events-access-control)
    function transfer(address to, uint256 amount) public returns (bool) {
        require(to != address(0), "Zero address par nahi bhej sakte");
        require(balanceOf[msg.sender] >= amount, "Balance kam hai");

        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;

        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        require(spender != address(0), "Zero address ko approve nahi kar sakte");

        allowance[msg.sender][spender] = amount;

        emit Approval(msg.sender, spender, amount);
        return true;
    }

    // forge-lint: disable-next-item(missing-events-access-control)
    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        require(to != address(0), "Zero address par nahi bhej sakte");
        require(balanceOf[from] >= amount, "Balance kam hai");
        require(allowance[from][msg.sender] >= amount, "Allowance kam hai");

        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;

        emit Transfer(from, to, amount);
        return true;
    }
}
