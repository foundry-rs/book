// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface EnvVm {
    function setEnv(string calldata name, string calldata value) external;
    function envExists(string calldata name) external view returns (bool result);
    function resolveEnv(string calldata input) external returns (string memory);
    function expectRevert(bytes calldata revertData) external;
    function assertTrue(bool condition) external pure;
    function assertFalse(bool condition) external pure;
    function assertEq(string calldata left, string calldata right) external pure;
}
