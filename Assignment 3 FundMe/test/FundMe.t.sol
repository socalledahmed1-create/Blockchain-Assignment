// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    address user = makeAddr("user");
    uint256 constant SEND_AMOUNT = 1 ether;

    function setUp() public {
        fundMe = new FundMe();
        vm.deal(user, 10 ether);
    }

    function testOwnerIsDeployer() public view {
        assertEq(fundMe.owner(), address(this));
    }

    function testFundRecordsContribution() public {
        vm.prank(user);
        fundMe.fund{value: SEND_AMOUNT}();

        assertEq(fundMe.getContribution(user), SEND_AMOUNT);
        assertEq(fundMe.getBalance(), SEND_AMOUNT);
    }

    function testFundWithZeroEthReverts() public {
        vm.prank(user);
        vm.expectRevert();
        fundMe.fund{value: 0}();
    }

    function testOnlyOwnerCanWithdraw() public {
        vm.prank(user);
        fundMe.fund{value: SEND_AMOUNT}();

        vm.prank(user);
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testOwnerCanWithdraw() public {
        vm.prank(user);
        fundMe.fund{value: SEND_AMOUNT}();

        uint256 ownerBalanceBefore = address(this).balance;
        fundMe.withdraw();

        assertEq(fundMe.getBalance(), 0);
        assertEq(fundMe.getContribution(user), 0);
        assertEq(address(this).balance, ownerBalanceBefore + SEND_AMOUNT);
    }

    receive() external payable {}
}