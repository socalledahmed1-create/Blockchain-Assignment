// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Caller, Callee} from "../src/CallerCallee.sol";

contract CallerCalleeTest {
    Caller internal caller;
    Callee internal callee;

    function setUp() public {
        caller = new Caller();
        callee = new Callee();
    }

    function testCallSucceedsAndReturnsData() public {
        (bool success, uint256 returned) = caller.callSetValue(address(callee), 21);
        require(success, "call should succeed");
        require(returned == 42, "returned data is double");
    }

    function testCalleeStorageUpdated() public {
        caller.callSetValue(address(callee), 7);
        require(callee.storedValue() == 7, "B storage updated");
        require(callee.lastCaller() == address(caller), "B saw A as caller");
    }

    function testUnsuccessfulCallReturnsFalseNotRevert() public {
        (bool success, bytes memory returnData) = caller.callFailing(address(callee));
        require(!success, "success flag false");
        require(returnData.length > 0, "revert data returned");
        require(callee.storedValue() == 0, "storage unchanged");
    }

    function testCallAnyWithEncodedPayload() public {
        bytes memory payload = abi.encodeWithSignature("setValue(uint256)", 100);
        (bool success, bytes memory returnData) = caller.callAny(address(callee), payload);
        require(success, "callAny succeeds");
        require(abi.decode(returnData, (uint256)) == 200, "decoded return");
        require(callee.storedValue() == 100, "storage is 100");
    }

    function testCallToEmptyAddressSucceedsWithNoData() public {
        // Khali address par call() success deta hai lekin data nahi:
        // yahi wajah hai ke target check karna zaroori hota hai.
        (bool success, bytes memory returnData) =
            caller.callAny(address(0xDEAD), abi.encodeWithSignature("setValue(uint256)", 1));
        require(success, "empty address call succeeds");
        require(returnData.length == 0, "no return data");
    }
}
