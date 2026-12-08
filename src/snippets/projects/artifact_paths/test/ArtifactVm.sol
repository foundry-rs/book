// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface ArtifactVm {
    function getArtifactPathByCode(bytes calldata code) external view returns (string memory path);
    function getArtifactPathByDeployedCode(bytes calldata deployedCode) external view returns (string memory path);
    function deployCode(string calldata artifactPath) external returns (address deployedAddress);
    function projectRoot() external view returns (string memory path);
    function expectRevert(bytes calldata revertData) external;
    function assertEq(string calldata left, string calldata right) external pure;
    function assertEq(bytes calldata left, bytes calldata right) external pure;
}
