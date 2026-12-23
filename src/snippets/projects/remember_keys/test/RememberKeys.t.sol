// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {WalletVm} from "./WalletVm.sol";

contract RememberKeysTest {
    WalletVm constant vm = WalletVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    string constant MNEMONIC = "test test test test test test test test test test test junk";

    // [!region remember-keys]
    function testRememberKeys() public {
        address[] memory signers = vm.rememberKeys(MNEMONIC, "m/44'/60'/0'/0/", 3);

        // The addresses at m/44'/60'/0'/0/0, m/44'/60'/0'/0/1 and m/44'/60'/0'/0/2.
        vm.assertEq(signers.length, 3);
        for (uint32 i = 0; i < 3; i++) {
            vm.assertEq(signers[i], vm.addr(vm.deriveKey(MNEMONIC, i)));
        }
    }
    // [!endregion remember-keys]

    function testPathWithoutTrailingSlash() public {
        vm.assertEq(vm.rememberKeys(MNEMONIC, "m/44'/60'/0'/0", 2), vm.rememberKeys(MNEMONIC, "m/44'/60'/0'/0/", 2));
    }

    function testLanguage() public {
        vm.assertEq(
            vm.rememberKeys(MNEMONIC, "m/44'/60'/0'/0/", "english", 2), vm.rememberKeys(MNEMONIC, "m/44'/60'/0'/0/", 2)
        );
        vm.assertEq(
            vm.rememberKeys(
                unicode"あいこくしん あいこくしん あいこくしん あいこくしん あいこくしん あいこくしん あいこくしん あいこくしん あいこくしん あいこくしん あいこくしん あおぞら",
                "m/44'/60'/0'/0/",
                "japanese",
                2
            )
            .length,
            2
        );
    }

    function testUnsupportedLanguageReverts() public {
        vm.expectRevert(
            abi.encodeWithSignature(
                "CheatcodeError(string)", "vm.rememberKeys: unsupported mnemonic language: \"klingon\""
            )
        );
        this.rememberKeys("klingon");
    }

    function rememberKeys(string calldata language) external {
        vm.rememberKeys(MNEMONIC, "m/44'/60'/0'/0/", language, 1);
    }
}
