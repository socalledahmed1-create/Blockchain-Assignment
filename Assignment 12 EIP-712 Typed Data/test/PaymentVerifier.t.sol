// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {PaymentVerifier} from "../src/PaymentVerifier.sol";

interface Vm {
    function addr(uint256 privateKey) external pure returns (address);
    function sign(uint256 privateKey, bytes32 digest)
        external
        pure
        returns (uint8 v, bytes32 r, bytes32 s);
    function warp(uint256 timestamp) external;
    function chainId(uint256 newChainId) external;
    function expectRevert() external;
}

contract PaymentVerifierTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    PaymentVerifier internal verifier;
    uint256 internal signerKey = 0xA11CE;
    address internal signer;
    address internal recipient = address(0xBEEF);

    function setUp() public {
        verifier = new PaymentVerifier();
        signer = vm.addr(signerKey);
    }

    function _payment() internal view returns (PaymentVerifier.Payment memory) {
        return PaymentVerifier.Payment({
            recipient: recipient,
            amount: 5 ether,
            nonce: 1,
            deadline: block.timestamp + 1 days
        });
    }

    function _sign(PaymentVerifier.Payment memory payment) internal view returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, verifier.getDigest(payment));
        return abi.encodePacked(r, s, v);
    }

    function testVerifyPaymentOnChain() public view {
        PaymentVerifier.Payment memory payment = _payment();
        bytes memory signature = _sign(payment);
        require(verifier.verify(payment, signature, signer), "verify true hona chahiye");
        require(verifier.recoverSigner(payment, signature) == signer, "signer recover hona chahiye");
    }

    function testChangedAmountFailsVerification() public view {
        PaymentVerifier.Payment memory payment = _payment();
        bytes memory signature = _sign(payment);
        payment.amount = 50 ether;
        require(!verifier.verify(payment, signature, signer), "badli amount fail honi chahiye");
    }

    function testChangedRecipientFailsVerification() public view {
        PaymentVerifier.Payment memory payment = _payment();
        bytes memory signature = _sign(payment);
        payment.recipient = address(0xCAFE);
        require(!verifier.verify(payment, signature, signer), "badla recipient fail hona chahiye");
    }

    function testExpiredPaymentFailsVerification() public {
        PaymentVerifier.Payment memory payment = _payment();
        bytes memory signature = _sign(payment);
        vm.warp(block.timestamp + 2 days);
        require(!verifier.verify(payment, signature, signer), "expired payment fail honi chahiye");
    }

    function testDomainBindsChainAndContract() public {
        PaymentVerifier.Payment memory payment = _payment();
        bytes memory signature = _sign(payment);
        bytes32 separatorBefore = verifier.domainSeparator();
        // Chain badal jaye to domain separator badal jata hai aur wahi
        // signature ab verify nahi hoti.
        vm.chainId(11155111);
        require(verifier.domainSeparator() != separatorBefore, "domain separator badalna chahiye");
        require(!verifier.verify(payment, signature, signer), "dusri chain par signature fail");
    }

    function testNonceCanBeUsedOnlyOnce() public {
        PaymentVerifier.Payment memory payment = _payment();
        bytes memory signature = _sign(payment);
        require(verifier.verifyAndUse(payment, signature, signer), "pehli dafa verify hona chahiye");
        vm.expectRevert();
        verifier.verifyAndUse(payment, signature, signer);
    }
}
