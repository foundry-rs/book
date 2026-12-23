// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {WalletVm} from "../test/WalletVm.sol";

contract Counter {
    uint256 public number;

    function increment() external {
        number++;
    }
}

contract RememberKeysScript {
    WalletVm constant vm = WalletVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // [!region run]
    function run() external {
        string memory mnemonic = "test test test test test test test test test test test junk";
        address[] memory signers = vm.rememberKeys(mnemonic, "m/44'/60'/0'/0/", 3);

        // Send one transaction from each signer.
        for (uint256 i = 0; i < signers.length; i++) {
            vm.startBroadcast(signers[i]);
            new Counter();
            vm.stopBroadcast();
        }
    }
    // [!endregion run]
}
