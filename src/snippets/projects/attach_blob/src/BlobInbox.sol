// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract BlobInbox {
    bytes32 public lastBlobHash;

    function submit() external {
        lastBlobHash = blobhash(0);
    }
}
