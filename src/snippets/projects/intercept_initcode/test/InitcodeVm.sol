// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface InitcodeVm {
    function interceptInitcode() external;
    function computeCreate2Address(bytes32 salt, bytes32 initCodeHash, address deployer) external pure returns (address);
    function assertEq(address left, address right) external pure;
    function assertEq(bytes calldata left, bytes calldata right) external pure;
    function assertEq(uint256 left, uint256 right) external pure;
    function getNonce(address account) external view returns (uint64 nonce);
    function expectRevert(bytes calldata revertData) external;
}
