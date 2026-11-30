// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {NonceVm} from "./NonceVm.sol";

NonceVm constant vm = NonceVm(address(uint160(uint256(keccak256("hevm cheat code")))));

contract SignWithNonceUnsafeTest {
    uint256 constant ALICE_PK = 0xa11ce;

    // [!region sign-with-nonce-unsafe]
    function testSignWithNonceUnsafe() public pure {
        address alice = vm.addr(ALICE_PK);
        bytes32 digest = keccak256("message");

        (uint8 v, bytes32 r, bytes32 s) = vm.signWithNonceUnsafe(ALICE_PK, digest, 1);
        vm.assertEq(ecrecover(digest, v, r, s), alice);

        // With k = 1, r is the x coordinate of the secp256k1 generator point.
        vm.assertEq(r, 0x79be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798);
    }

    // [!endregion sign-with-nonce-unsafe]

    // [!region sign-with-nonce-unsafe-reuse]
    function testNonceReuseSharesR() public pure {
        uint256 k = 0x1234;
        (, bytes32 r1, bytes32 s1) = vm.signWithNonceUnsafe(ALICE_PK, keccak256("first"), k);
        (, bytes32 r2, bytes32 s2) = vm.signWithNonceUnsafe(ALICE_PK, keccak256("second"), k);

        // Reusing k gives the same r for different digests, which leaks the private key.
        vm.assertEq(r1, r2);
        vm.assertNotEq(s1, s2);

        // vm.sign derives k from the key and digest (RFC 6979), so r differs.
        (, bytes32 r3,) = vm.sign(ALICE_PK, keccak256("first"));
        (, bytes32 r4,) = vm.sign(ALICE_PK, keccak256("second"));
        vm.assertNotEq(r3, r4);
    }
    // [!endregion sign-with-nonce-unsafe-reuse]

    function testZeroNonceReverts() public {
        vm.expectRevert(bytes("vm.signWithNonceUnsafe: nonce cannot be 0"));
        this.signWithNonce(0);
    }

    function signWithNonce(uint256 k) external pure returns (uint8, bytes32, bytes32) {
        return vm.signWithNonceUnsafe(ALICE_PK, keccak256("message"), k);
    }
}
