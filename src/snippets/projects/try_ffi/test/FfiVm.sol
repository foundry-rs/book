// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface FfiVm {
    struct FfiResult {
        int32 exitCode;
        bytes stdout;
        bytes stderr;
    }

    function ffi(string[] calldata commandInput) external returns (bytes memory result);
    function tryFfi(string[] calldata commandInput) external returns (FfiResult memory result);
    function assertEq(int256 left, int256 right) external pure;
    function assertEq(bytes calldata left, bytes calldata right) external pure;
    function assertEq(string calldata left, string calldata right) external pure;
    function expectRevert() external;
    function expectRevert(bytes calldata revertData) external;
}
