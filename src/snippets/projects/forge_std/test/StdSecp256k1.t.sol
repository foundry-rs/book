// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

// [!region example]
import {Test} from "forge-std/Test.sol";
import {StdSecp256k1} from "forge-std/StdSecp256k1.sol";
import {Vm} from "forge-std/Vm.sol";

contract StdSecp256k1Test is Test {
    function test_publicKey() public {
        Vm.Wallet memory wallet = vm.createWallet("alice");

        assertTrue(StdSecp256k1.isOnCurve(wallet.publicKeyX, wallet.publicKeyY));
        assertTrue(StdSecp256k1.isValidNonZeroScalar(wallet.privateKey));
        assertEq(StdSecp256k1.toAddress(wallet.publicKeyX, wallet.publicKeyY), wallet.addr);
    }
}
// [!endregion example]
