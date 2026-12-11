// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {AhmedToken} from "../src/AhmedToken.sol";
import {AhmedNFT} from "../src/AhmedNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";
import {MarketplaceFactory} from "../src/MarketplaceFactory.sol";

contract MarketplaceFactoryTest is Test {
    MarketplaceFactory factory;
    address creator = makeAddr("creator");
    address otherCreator = makeAddr("otherCreator");
    address buyer = makeAddr("buyer");

    function setUp() public {
        factory = new MarketplaceFactory();
    }

    function testCreateMarketplaceDeploysAllThree() public {
        vm.prank(creator);
        (address tokenAddress, address nftAddress, address marketplaceAddress) =
            factory.createMarketplace(1000);

        assertTrue(tokenAddress != address(0));
        assertTrue(nftAddress != address(0));
        assertTrue(marketplaceAddress != address(0));
        assertTrue(tokenAddress != nftAddress);
        assertTrue(nftAddress != marketplaceAddress);

        AhmedToken token = AhmedToken(tokenAddress);
        NFTMarketplace marketplace = NFTMarketplace(marketplaceAddress);

        assertEq(token.totalSupply(), 1000 * 10 ** 18);
        assertEq(token.balanceOf(creator), token.totalSupply());
        assertEq(address(marketplace.paymentToken()), tokenAddress);
        assertEq(address(marketplace.nft()), nftAddress);
        assertEq(marketplace.owner(), creator);
        assertEq(marketplace.price(), 5 * 10 ** 18);
    }

    function testDeploymentRecordedPerCreator() public {
        vm.prank(creator);
        (address tokenAddress, address nftAddress, address marketplaceAddress) =
            factory.createMarketplace(1000);

        assertEq(factory.getDeploymentCount(creator), 1);
        assertEq(factory.totalDeployments(), 1);

        (address recordedToken, address recordedNft, address recordedMarketplace) =
            factory.getDeployment(creator, 0);

        assertEq(recordedToken, tokenAddress);
        assertEq(recordedNft, nftAddress);
        assertEq(recordedMarketplace, marketplaceAddress);
    }

    function testDifferentCreatorsGetSeparateDeployments() public {
        vm.prank(creator);
        (address firstToken,,) = factory.createMarketplace(1000);

        vm.prank(otherCreator);
        (address secondToken,,) = factory.createMarketplace(500);

        assertTrue(firstToken != secondToken);
        assertEq(factory.getDeploymentCount(creator), 1);
        assertEq(factory.getDeploymentCount(otherCreator), 1);
        assertEq(factory.totalDeployments(), 2);
        assertEq(AhmedToken(firstToken).balanceOf(creator), 1000 * 10 ** 18);
        assertEq(AhmedToken(secondToken).balanceOf(otherCreator), 500 * 10 ** 18);
    }

    function testFactoryMarketplaceWorksEndToEnd() public {
        vm.prank(creator);
        (address tokenAddress, address nftAddress, address marketplaceAddress) =
            factory.createMarketplace(1000);

        AhmedToken token = AhmedToken(tokenAddress);
        AhmedNFT nft = AhmedNFT(nftAddress);
        NFTMarketplace marketplace = NFTMarketplace(marketplaceAddress);

        vm.prank(creator);
        token.transfer(buyer, 100 * 10 ** 18);

        vm.startPrank(buyer);
        token.approve(marketplaceAddress, 5 * 10 ** 18);
        uint256 tokenId = marketplace.buyNFT("ipfs://factory-nft-1");
        vm.stopPrank();

        assertEq(token.balanceOf(marketplaceAddress), 5 * 10 ** 18);
        assertEq(nft.ownerOf(tokenId), buyer);
    }

    function testGetDeploymentOutOfRangeReverts() public {
        vm.expectRevert();
        factory.getDeployment(creator, 0);
    }
}