// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {AhmedToken} from "../src/AhmedToken.sol";
import {AhmedNFT} from "../src/AhmedNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";

contract NFTMarketplaceTest is Test {
    AhmedToken token;
    AhmedNFT nft;
    NFTMarketplace marketplace;
    address buyer = makeAddr("buyer");

    uint256 constant PRICE = 5 * 10 ** 18;

    function setUp() public {
        token = new AhmedToken(1000);
        nft = new AhmedNFT();
        marketplace = new NFTMarketplace(address(token), address(nft));

        token.transfer(buyer, 100 * 10 ** 18);
    }

    function testPriceIsFiveTokens() public view {
        assertEq(marketplace.price(), PRICE);
    }

    function testApproveFiveTokensAndBuyNft() public {
        uint256 buyerBalanceBefore = token.balanceOf(buyer);

        vm.startPrank(buyer);
        token.approve(address(marketplace), PRICE);
        uint256 tokenId = marketplace.buyNFT("ipfs://marketplace-nft-1");
        vm.stopPrank();

        assertEq(token.balanceOf(buyer), buyerBalanceBefore - PRICE);
        assertEq(token.balanceOf(address(marketplace)), PRICE);
        assertEq(token.allowance(buyer, address(marketplace)), 0);
        assertEq(nft.ownerOf(tokenId), buyer);
        assertEq(nft.balanceOf(buyer), 1);
        assertEq(marketplace.totalSold(), 1);
    }

    function testBuyWithoutApproveReverts() public {
        vm.prank(buyer);
        vm.expectRevert();
        marketplace.buyNFT("ipfs://marketplace-nft-1");
    }

    function testBuyWithLessApproveReverts() public {
        vm.startPrank(buyer);
        token.approve(address(marketplace), 4 * 10 ** 18);
        vm.expectRevert();
        marketplace.buyNFT("ipfs://marketplace-nft-1");
        vm.stopPrank();
    }

    function testOwnerCanWithdrawPayments() public {
        vm.startPrank(buyer);
        token.approve(address(marketplace), PRICE);
        marketplace.buyNFT("ipfs://marketplace-nft-1");
        vm.stopPrank();

        uint256 ownerBalanceBefore = token.balanceOf(address(this));
        marketplace.withdrawPayments();

        assertEq(token.balanceOf(address(marketplace)), 0);
        assertEq(token.balanceOf(address(this)), ownerBalanceBefore + PRICE);
    }
}
