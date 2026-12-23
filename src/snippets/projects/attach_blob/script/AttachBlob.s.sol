// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {BlobScriptVm} from "./BlobScriptVm.sol";
import {BlobInbox} from "../src/BlobInbox.sol";

contract AttachBlobScript {
    BlobScriptVm constant vm = BlobScriptVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // [!region attach-blob]
    function run() external {
        vm.startBroadcast();
        BlobInbox inbox = new BlobInbox();

        // The next broadcast call is sent as a blob transaction.
        vm.attachBlob("Hello from a blob");
        inbox.submit();

        vm.stopBroadcast();
    }
    // [!endregion attach-blob]
}
