// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {AhmedToken} from "../src/AhmedToken.sol";

contract AhmedTokenTest is Test {
    AhmedToken token;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address spender = makeAddr("spender");

    uint256 constant INITIAL_SUPPLY = 1000;

    function setUp() public {
        token = new AhmedToken(INITIAL_SUPPLY);
    }

    function testInitialSupply() public view {
        assertEq(token.totalSupply(), INITIAL_SUPPLY * 10 ** 18);
        assertEq(token.balanceOf(address(this)), token.totalSupply());
        assertEq(token.name(), "Ahmed Token");
        assertEq(token.symbol(), "AHD");
    }

    function testTransfer() public {
        uint256 amount = 100 * 10 ** 18;
        token.transfer(alice, amount);

        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(address(this)), token.totalSupply() - amount);
    }

    function testTransferMoreThanBalanceReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transfer(bob, 1 * 10 ** 18);
    }

    function testApproveAndTransferFrom() public {
        uint256 approveAmount = 50 * 10 ** 18;
        uint256 spendAmount = 30 * 10 ** 18;

        token.approve(spender, approveAmount);
        assertEq(token.allowance(address(this), spender), approveAmount);

        vm.prank(spender);
        token.transferFrom(address(this), bob, spendAmount);

        assertEq(token.balanceOf(bob), spendAmount);
        assertEq(token.allowance(address(this), spender), approveAmount - spendAmount);
    }

    function testTransferFromMoreThanAllowanceReverts() public {
        token.approve(spender, 10 * 10 ** 18);

        vm.prank(spender);
        vm.expectRevert();
        token.transferFrom(address(this), bob, 20 * 10 ** 18);
    }
}
