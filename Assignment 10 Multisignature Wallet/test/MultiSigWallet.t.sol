// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MultiSigWallet} from "../src/MultiSigWallet.sol";

interface Vm {
    function prank(address sender) external;
    function deal(address account, uint256 amount) external;
    function expectRevert() external;
}

contract MultiSigWalletTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MultiSigWallet internal wallet;
    address internal owner1 = address(0x1111);
    address internal owner2 = address(0x2222);
    address internal owner3 = address(0x3333);
    address internal recipient = address(0x4444);
    address internal outsider = address(0x5555);

    function setUp() public {
        address[] memory owners = new address[](3);
        owners[0] = owner1;
        owners[1] = owner2;
        owners[2] = owner3;
        wallet = new MultiSigWallet(owners, 2);
        vm.deal(address(wallet), 10 ether);
    }

    function testThreeOwnersAndTwoApprovalsRequired() public view {
        require(wallet.getOwners().length == 3, "teen owners");
        require(wallet.requiredApprovals() == 2, "2 approvals lazmi");
        require(wallet.isOwner(owner1) && wallet.isOwner(owner2) && wallet.isOwner(owner3), "sab owners");
        require(!wallet.isOwner(outsider), "outsider owner nahi");
    }

    function testOneApprovalIsNotEnough() public {
        vm.prank(owner1);
        uint256 txId = wallet.submitTransaction(recipient, 1 ether);
        (, , , uint256 confirmations) = wallet.getTransaction(txId);
        require(confirmations == 1, "sirf ek approval");
        vm.prank(owner1);
        vm.expectRevert();
        wallet.executeTransaction(txId);
        require(recipient.balance == 0, "payment nahi gayi");
    }

    function testTwoDistinctApprovalsExecutePayment() public {
        vm.prank(owner1);
        uint256 txId = wallet.submitTransaction(recipient, 2 ether);
        vm.prank(owner2);
        wallet.confirmTransaction(txId);
        vm.prank(owner3);
        wallet.executeTransaction(txId);
        require(recipient.balance == 2 ether, "recipient ko 2 ETH mile");
        require(address(wallet).balance == 8 ether, "wallet mein 8 ETH bache");
    }

    function testPaymentExecutesOnlyOnce() public {
        vm.prank(owner1);
        uint256 txId = wallet.submitTransaction(recipient, 1 ether);
        vm.prank(owner2);
        wallet.confirmTransaction(txId);
        vm.prank(owner1);
        wallet.executeTransaction(txId);
        vm.prank(owner2);
        vm.expectRevert();
        wallet.executeTransaction(txId);
        require(recipient.balance == 1 ether, "payment sirf ek dafa gayi");
    }

    function testSameOwnerCannotApproveTwice() public {
        vm.prank(owner1);
        uint256 txId = wallet.submitTransaction(recipient, 1 ether);
        vm.prank(owner1);
        vm.expectRevert();
        wallet.confirmTransaction(txId);
    }

    function testNonOwnerCannotSubmitOrConfirm() public {
        vm.prank(outsider);
        vm.expectRevert();
        wallet.submitTransaction(recipient, 1 ether);
        vm.prank(owner1);
        uint256 txId = wallet.submitTransaction(recipient, 1 ether);
        vm.prank(outsider);
        vm.expectRevert();
        wallet.confirmTransaction(txId);
    }
}
