// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface RecordVm {
    function record() external;
    function stopRecord() external;
    function accesses(address target) external returns (bytes32[] memory reads, bytes32[] memory writes);
    function assertEq(uint256 left, uint256 right) external pure;
}
