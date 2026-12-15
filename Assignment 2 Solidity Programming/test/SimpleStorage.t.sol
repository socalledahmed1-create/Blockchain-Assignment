// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {SimpleStorage} from "../src/SimpleStorage.sol";

contract SimpleStorageTest is Test {
    SimpleStorage simpleStorage;

    event NumberUpdated(address indexed user, uint256 oldNumber, uint256 newNumber);

    function setUp() public {
        simpleStorage = new SimpleStorage();
    }

    function testInitialNumberIsZero() public view {
        assertEq(simpleStorage.getNumber(), 0);
    }

    function testSetAndGetNumber() public {
        simpleStorage.setNumber(7);
        assertEq(simpleStorage.getNumber(), 7);
    }

    function testSetNumberEmitsEvent() public {
        vm.expectEmit(true, false, false, true);
        emit NumberUpdated(address(this), 0, 7);
        simpleStorage.setNumber(7);
    }
}
