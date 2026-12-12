// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {CounterV1, CounterV2} from "../src/Counter.sol";
import {ERC1967Proxy} from "../src/ERC1967Proxy.sol";

interface Vm {
    function prank(address sender) external;
    function expectRevert() external;
}

contract CounterTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    CounterV1 internal implementationV1;
    ERC1967Proxy internal proxy;
    CounterV1 internal counter; // proxy ko V1 samajh kar bulana
    address internal owner = address(0xA11CE);
    address internal stranger = address(0xB0B);

    function setUp() public {
        implementationV1 = new CounterV1();
        bytes memory initData =
            abi.encodeWithSignature("initialize(address,uint256)", owner, 10);
        proxy = new ERC1967Proxy(address(implementationV1), initData);
        counter = CounterV1(address(proxy));
    }

    function testProxyStartsWithInitialValue() public view {
        require(counter.getValue() == 10, "initial value 10");
        require(counter.owner() == owner, "owner set");
        require(proxy.implementation() == address(implementationV1), "points to V1");
    }

    function testOwnerSetsValueThroughProxy() public {
        vm.prank(owner);
        counter.setValue(42);
        require(counter.getValue() == 42, "value 42 through proxy");
    }

    function testUpgradePreservesValueAndAddsFunction() public {
        vm.prank(owner);
        counter.setValue(42);

        CounterV2 implementationV2 = new CounterV2();
        vm.prank(owner);
        counter.upgradeTo(address(implementationV2));

        // Wahi proxy address, purani value mehfooz.
        CounterV2 counterV2 = CounterV2(address(proxy));
        require(counterV2.getValue() == 42, "old value preserved");
        require(counterV2.version() == 2, "now V2");

        // Naya function usi address par chalta hai.
        vm.prank(owner);
        uint256 newValue = counterV2.increment();
        require(newValue == 43, "increment works");
        require(counterV2.getValue() == 43, "value 43");
    }

    function testNonOwnerCannotUpgrade() public {
        CounterV2 implementationV2 = new CounterV2();
        vm.prank(stranger);
        vm.expectRevert();
        counter.upgradeTo(address(implementationV2));
    }

    function testCannotInitializeTwice() public {
        vm.expectRevert();
        counter.initialize(stranger, 999);
        require(counter.owner() == owner, "owner unchanged");
    }

    function testNonOwnerCannotSetValue() public {
        vm.prank(stranger);
        vm.expectRevert();
        counter.setValue(1);
    }
}
