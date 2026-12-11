// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {AhmedNFT} from "../src/AhmedNFT.sol";

contract AhmedNFTTest is Test {
    AhmedNFT nft;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        nft = new AhmedNFT();
    }

    function testMintTwoNftsWithDistinctIds() public {
        uint256 firstId = nft.mint(alice, "ipfs://ahmed-nft-1");
        uint256 secondId = nft.mint(alice, "ipfs://ahmed-nft-2");

        assertEq(firstId, 1);
        assertEq(secondId, 2);
        assertTrue(firstId != secondId);
        assertEq(nft.ownerOf(firstId), alice);
        assertEq(nft.ownerOf(secondId), alice);
        assertEq(nft.balanceOf(alice), 2);
        assertEq(nft.tokenURI(firstId), "ipfs://ahmed-nft-1");
        assertEq(nft.tokenURI(secondId), "ipfs://ahmed-nft-2");
    }

    function testTransferOneNftAndCheckOwners() public {
        uint256 firstId = nft.mint(alice, "ipfs://ahmed-nft-1");
        uint256 secondId = nft.mint(alice, "ipfs://ahmed-nft-2");

        vm.prank(alice);
        nft.transferFrom(alice, bob, firstId);

        assertEq(nft.ownerOf(firstId), bob);
        assertEq(nft.ownerOf(secondId), alice);
        assertEq(nft.balanceOf(alice), 1);
        assertEq(nft.balanceOf(bob), 1);
    }

    function testNonOwnerCannotTransfer() public {
        uint256 tokenId = nft.mint(alice, "ipfs://ahmed-nft-1");

        vm.prank(bob);
        vm.expectRevert();
        nft.transferFrom(alice, bob, tokenId);
    }

    function testApproveAndTransfer() public {
        uint256 tokenId = nft.mint(alice, "ipfs://ahmed-nft-1");

        vm.prank(alice);
        nft.approve(bob, tokenId);
        assertEq(nft.getApproved(tokenId), bob);

        vm.prank(bob);
        nft.transferFrom(alice, bob, tokenId);

        assertEq(nft.ownerOf(tokenId), bob);
        assertEq(nft.getApproved(tokenId), address(0));
    }

    function testOwnerOfNonExistentTokenReverts() public {
        vm.expectRevert();
        nft.ownerOf(999);
    }
}