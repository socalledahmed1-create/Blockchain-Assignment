// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {FoundryDemo} from "../src/FoundryDemo.sol";

contract FoundryDemoTest is Test {
    FoundryDemo demo;
    address user = makeAddr("user");

    event NumberUpdated(address indexed user, uint256 oldNumber, uint256 newNumber);

    function setUp() public {
        demo = new FoundryDemo();
    }

    function testOwnerIsDeployer() public view {
        assertEq(demo.owner(), address(this));
        assertEq(demo.getNumber(), 0);
    }

    function testSuccessfulCall() public {
        vm.expectEmit(true, false, false, true);
        emit NumberUpdated(address(this), 0, 42);

        demo.setNumber(42);

        assertEq(demo.getNumber(), 42);
    }

    function testRevertingCall() public {
        vm.prank(user);
        vm.expectRevert("Sirf owner number badal sakta hai");
        demo.setNumber(42);
    }
}
