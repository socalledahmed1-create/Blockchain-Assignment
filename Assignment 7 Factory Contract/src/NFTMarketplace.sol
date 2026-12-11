// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AhmedToken} from "./AhmedToken.sol";
import {AhmedNFT} from "./AhmedNFT.sol";

// Assignment 7: Factory contract
// NFT marketplace - factory se deploy hota hai, owner creator hota hai
contract NFTMarketplace {
    AhmedToken public paymentToken;
    AhmedNFT public nft;
    address public owner;
    uint256 public price;
    uint256 public totalSold;

    event NFTPurchased(address indexed buyer, uint256 indexed tokenId, uint256 price);
    event PaymentsWithdrawn(address indexed owner, uint256 amount);

    constructor(address paymentTokenAddress, address nftAddress, address marketplaceOwner) {
        require(marketplaceOwner != address(0), "Owner zero address nahi ho sakta");
        paymentToken = AhmedToken(paymentTokenAddress);
        nft = AhmedNFT(nftAddress);
        owner = marketplaceOwner;
        price = 5 * 10 ** 18;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Sirf owner ye kar sakta hai");
        _;
    }

    // forge-lint: disable-next-item(reentrancy-events)
    function buyNFT(string memory uri) public returns (uint256) {
        bool paid = paymentToken.transferFrom(msg.sender, address(this), price);
        require(paid, "Payment fail ho gayi");

        uint256 tokenId = nft.mint(msg.sender, uri);
        totalSold++;

        emit NFTPurchased(msg.sender, tokenId, price);
        return tokenId;
    }

    function withdrawPayments() public onlyOwner {
        uint256 amount = paymentToken.balanceOf(address(this));
        require(amount > 0, "Nikaalne ke liye kuch nahi hai");

        emit PaymentsWithdrawn(owner, amount);

        bool sent = paymentToken.transfer(owner, amount);
        require(sent, "Withdraw fail ho gaya");
    }
}
