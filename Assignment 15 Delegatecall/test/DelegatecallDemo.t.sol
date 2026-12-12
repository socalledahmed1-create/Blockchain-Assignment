// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Logic, ProxyA} from "../src/DelegatecallDemo.sol";

interface Vm {
    function prank(address sender) external;
}

contract DelegatecallDemoTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    Logic internal logic;
    ProxyA internal proxyA;
    address internal user = address(0xA11CE);

    function setUp() public {
        logic = new Logic();
        proxyA = new ProxyA(address(logic));
    }

    function testDelegatecallWritesToAStorage() public {
        (bool success, uint256 returned) = proxyA.delegateSetValue(42);
        require(success, "delegatecall succeeds");
        require(returned == 42, "return data");
        require(proxyA.value() == 42, "A storage updated");
    }

    function testLogicStorageUnchanged() public {
        proxyA.delegateSetValue(42);
        require(logic.value() == 0, "B storage untouched");
        require(logic.lastSender() == address(0), "B sender untouched");
    }

    function testMsgSenderIsOriginalCaller() public {
        vm.prank(user);
        proxyA.delegateSetValue(7);
        // Delegated code ko msg.sender asal user nazar aata hai, A nahi.
        require(proxyA.lastSender() == user, "sender is user, not A");
    }

    function testDirectCallWritesToLogicStorage() public {
        vm.prank(user);
        logic.setValue(99);
        require(logic.value() == 99, "direct call writes B");
        require(proxyA.value() == 0, "A unchanged by direct call");
    }

    function testUnsuccessfulDelegatecallReturnsFalse() public {
        (bool success, bytes memory returnData) = proxyA.delegateFailing();
        require(!success, "success false");
        require(returnData.length > 0, "revert data");
        require(proxyA.value() == 0, "A storage unchanged");
    }
}
