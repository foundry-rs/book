// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {NonceVm} from "./NonceVm.sol";
import {Counter} from "../src/Counter.sol";

NonceVm constant vm = NonceVm(address(uint160(uint256(keccak256("hevm cheat code")))));

contract ResetNonceTest {
    // [!region reset-nonce]
    function testResetNonce() public {
        // An account without code goes back to nonce 0.
        address alice = address(0xa11ce);
        vm.setNonce(alice, 5);
        vm.resetNonce(alice);
        vm.assertEq(vm.getNonce(alice), 0);

        // A contract goes back to nonce 1, the nonce it was created with.
        Counter counter = new Counter();
        vm.setNonce(address(counter), 5);
        vm.resetNonce(address(counter));
        vm.assertEq(vm.getNonce(address(counter)), 1);
    }

    // [!endregion reset-nonce]

    // [!region reset-nonce-delegated]
    function testResetNonceDelegatedEoa() public {
        // An EOA with an EIP-7702 delegation is still an EOA, so it goes back to 0.
        address bob = address(0xb0b);
        Counter implementation = new Counter();
        vm.etch(bob, abi.encodePacked(hex"ef0100", address(implementation)));
        vm.setNonce(bob, 5);
        vm.resetNonce(bob);
        vm.assertEq(vm.getNonce(bob), 0);
    }
    // [!endregion reset-nonce-delegated]
}
