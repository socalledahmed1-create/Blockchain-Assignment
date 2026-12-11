// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Assignment 3: Fund Me contract
// Log ETH bhej sakte hain, lekin paisay sirf owner nikaal sakta hai
contract FundMe {
    address public owner;
    mapping(address => uint256) public contributions;
    address[] public contributors;

    event Funded(address indexed contributor, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Sirf owner ye kar sakta hai");
        _;
    }

    function fund() public payable {
        require(msg.value > 0, "ETH bhejna zaroori hai");
        if (contributions[msg.sender] == 0) {
            contributors.push(msg.sender);
        }
        contributions[msg.sender] += msg.value;
        emit Funded(msg.sender, msg.value);
    }

    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;

        for (uint256 i = 0; i < contributors.length; i++) {
            contributions[contributors[i]] = 0;
        }
        delete contributors;

        emit Withdrawn(owner, amount);

        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "Withdraw fail ho gaya");
    }

    function getContribution(address contributor) public view returns (uint256) {
        return contributions[contributor];
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    receive() external payable {
        fund();
    }
}