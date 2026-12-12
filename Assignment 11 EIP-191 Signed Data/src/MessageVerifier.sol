// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title EIP-191 Signed Data (Assignment 11) - Ahmed Raza
/// @notice Plain-text message sign karo, phir contract signature se signer ka
///         address recover kar ke verify karta hai. Message mein ek lafz bhi
///         badal jaye to recovered address signer se match nahi karta.
contract MessageVerifier {
    error InvalidSignatureLength();
    error InvalidSignature();

    /// @notice Message ka simple hash.
    function getMessageHash(string memory message) public pure returns (bytes32) {
        return keccak256(bytes(message));
    }

    /// @notice EIP-191 hash: message hash ke aagay Ethereum ka prefix lagta hai
    ///         taake ye signature kisi transaction ke liye istemal na ho sake.
    function getEthSignedMessageHash(string memory message) public pure returns (bytes32) {
        bytes32 messageHash = getMessageHash(message);
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", messageHash));
    }

    /// @notice Signature se signer ka address recover karo.
    function recoverSigner(string memory message, bytes memory signature)
        public
        pure
        returns (address)
    {
        bytes32 ethSignedMessageHash = getEthSignedMessageHash(message);
        (bytes32 r, bytes32 s, uint8 v) = splitSignature(signature);
        // forge-lint: disable-next-line(ecrecover)
        address signer = ecrecover(ethSignedMessageHash, v, r, s);
        if (signer == address(0)) revert InvalidSignature();
        return signer;
    }

    /// @notice Check karo ke signature waqai isi signer ki hai aur message
    ///         bilkul wahi hai jo sign kiya gaya tha.
    function verify(string memory message, bytes memory signature, address expectedSigner)
        external
        pure
        returns (bool)
    {
        return recoverSigner(message, signature) == expectedSigner;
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
