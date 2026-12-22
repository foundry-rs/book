// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {NonceVm} from "./NonceVm.sol";
import {Counter} from "../src/Counter.sol";

NonceVm constant vm = NonceVm(address(uint160(uint256(keccak256("hevm cheat code")))));

contract SetNonceUnsafeTest {
    // [!region set-nonce-unsafe]
    function testSetNonceUnsafe() public {
        address alice = address(0xa11ce);
        vm.setNonce(alice, 10);

        // setNonce would revert here, because 3 is lower than the current nonce.
        vm.setNonceUnsafe(alice, 3);
        vm.assertEq(vm.getNonce(alice), 3);
    }

    // [!endregion set-nonce-unsafe]

    // [!region set-nonce-unsafe-create]
    function testSetNonceUnsafeChangesCreateAddress() public {
        // The next contract this test deploys uses the nonce set here.
        vm.setNonceUnsafe(address(this), 42);
        Counter counter = new Counter();
        vm.assertEq(address(counter), vm.computeCreateAddress(address(this), 42));
        vm.assertEq(vm.getNonce(address(this)), 43);
    }
    // [!endregion set-nonce-unsafe-create]

    function testSetNonceRevertsWhenLower() public {
        vm.setNonce(address(0xa11ce), 10);
        vm.expectRevert(
            bytes(
                "vm.setNonce: new nonce (3) must be strictly equal to or higher than the account's current nonce (10)"
            )
        );
        this.setNonce(address(0xa11ce), 3);
    }

    function setNonce(address account, uint64 newNonce) external {
        vm.setNonce(account, newNonce);
    }
}
