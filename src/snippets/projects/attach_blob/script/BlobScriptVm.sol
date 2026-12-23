// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface BlobScriptVm {
    function attachBlob(bytes calldata blob) external;
    function startBroadcast() external;
    function stopBroadcast() external;
}
