// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MessageVerifier} from "../src/MessageVerifier.sol";

interface Vm {
    function addr(uint256 privateKey) external pure returns (address);
    function sign(uint256 privateKey, bytes32 digest)
        external
        pure
        returns (uint8 v, bytes32 r, bytes32 s);
    function expectRevert() external;
}

contract MessageVerifierTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MessageVerifier internal verifier;
    uint256 internal signerKey = 0xA11CE;
    address internal signer;
    string internal message = "Ahmed ne ye message sign kiya hai";

    function setUp() public {
        verifier = new MessageVerifier();
        signer = vm.addr(signerKey);
    }

    function _sign(string memory text) internal view returns (bytes memory) {
        bytes32 digest = verifier.getEthSignedMessageHash(text);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);
        return abi.encodePacked(r, s, v);
    }

    function testRecoverSignerFromSignature() public view {
        bytes memory signature = _sign(message);
        require(verifier.recoverSigner(message, signature) == signer, "signer recover hona chahiye");
    }

    function testVerifyReturnsTrueForCorrectMessage() public view {
        bytes memory signature = _sign(message);
        require(verifier.verify(message, signature, signer), "verify true hona chahiye");
    }

    function testChangedWordBreaksSignature() public view {
        bytes memory signature = _sign(message);
        string memory changed = "Ahmed ne ye message sign nahi kiya hai";
        require(!verifier.verify(changed, signature, signer), "badla hua message fail hona chahiye");
        require(verifier.recoverSigner(changed, signature) != signer, "recovered address alag hoga");
    }

    function testWrongExpectedSignerReturnsFalse() public view {
        bytes memory signature = _sign(message);
        address someoneElse = vm.addr(0xB0B);
        require(!verifier.verify(message, signature, someoneElse), "ghalat signer par false");
    }

    function testInvalidSignatureLengthReverts() public {
        bytes memory shortSignature = hex"1234";
        vm.expectRevert();
        verifier.recoverSigner(message, shortSignature);
    }
}
