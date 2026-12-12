// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title EIP-712 Typed Data (Assignment 12) - Ahmed Raza
/// @notice Payment message (recipient, amount, nonce, deadline) EIP-712 ke
///         tareeqay se sign hota hai. Domain mein chain ID aur is contract ka
///         address shamil hai, is liye signature sirf isi chain aur isi
///         contract par chalti hai. Contract on-chain verify karta hai.
contract PaymentVerifier {
    struct Payment {
        address recipient;
        uint256 amount;
        uint256 nonce;
        uint256 deadline;
    }

    bytes32 public constant PAYMENT_TYPEHASH = keccak256(
        "Payment(address recipient,uint256 amount,uint256 nonce,uint256 deadline)"
    );
    bytes32 public constant DOMAIN_TYPEHASH = keccak256(
        "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    );

    string public constant NAME = "Ahmed Payment";
    string public constant VERSION = "1";

    mapping(address => mapping(uint256 => bool)) public usedNonces;

    event PaymentVerified(
        address indexed signer, address indexed recipient, uint256 amount, uint256 nonce
    );

    error InvalidSignatureLength();
    error InvalidSignature();
    error PaymentExpired();
    error NonceAlreadyUsed();

    /// @notice Domain separator: ye batata hai ke signature kis app, kis chain
    ///         aur kis contract ke liye hai.
    function domainSeparator() public view returns (bytes32) {
        return keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                keccak256(bytes(NAME)),
                keccak256(bytes(VERSION)),
                block.chainid,
                address(this)
            )
        );
    }

    function hashPayment(Payment memory payment) public pure returns (bytes32) {
        return keccak256(
            abi.encode(
                PAYMENT_TYPEHASH, payment.recipient, payment.amount, payment.nonce, payment.deadline
            )
        );
    }

    /// @notice Ye digest sign hota hai: "\x19\x01" + domain + payment hash.
    function getDigest(Payment memory payment) public view returns (bytes32) {
        return keccak256(abi.encodePacked("\x19\x01", domainSeparator(), hashPayment(payment)));
    }

    function recoverSigner(Payment memory payment, bytes memory signature)
        public
        view
        returns (address)
    {
        (bytes32 r, bytes32 s, uint8 v) = splitSignature(signature);
        // forge-lint: disable-next-line(ecrecover)
        address signer = ecrecover(getDigest(payment), v, r, s);
        if (signer == address(0)) revert InvalidSignature();
        return signer;
    }

    /// @notice On-chain verification: signature sahi signer ki hai aur
    ///         deadline abhi baqi hai.
    function verify(Payment memory payment, bytes memory signature, address expectedSigner)
        public
        view
        returns (bool)
    {
        // forge-lint: disable-next-line(block-timestamp)
        if (block.timestamp > payment.deadline) return false;
        return recoverSigner(payment, signature) == expectedSigner;
    }

    /// @notice Verify kar ke nonce istemal shuda mark kar do, taake wahi
    ///         signature dobara istemal na ho sake (replay protection).
    function verifyAndUse(Payment memory payment, bytes memory signature, address expectedSigner)
        external
        returns (bool)
    {
        // forge-lint: disable-next-line(block-timestamp)
        if (block.timestamp > payment.deadline) revert PaymentExpired();
        if (usedNonces[expectedSigner][payment.nonce]) revert NonceAlreadyUsed();
        if (recoverSigner(payment, signature) != expectedSigner) return false;
        usedNonces[expectedSigner][payment.nonce] = true;
        emit PaymentVerified(expectedSigner, payment.recipient, payment.amount, payment.nonce);
        return true;
    }

    function splitSignature(bytes memory signature)
        internal
        pure
        returns (bytes32 r, bytes32 s, uint8 v)
    {
        if (signature.length != 65) revert InvalidSignatureLength();
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
    }
}
