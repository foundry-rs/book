// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface ForkVm {
    struct EthGetLogs {
        address emitter;
        bytes32[] topics;
        bytes data;
        bytes32 blockHash;
        uint64 blockNumber;
        bytes32 transactionHash;
        uint64 transactionIndex;
        uint256 logIndex;
        bool removed;
    }

    function createSelectFork(string calldata urlOrAlias, uint256 blockNumber) external returns (uint256 forkId);
    function envString(string calldata name) external view returns (string memory value);
    function eth_getLogs(uint256 fromBlock, uint256 toBlock, address target, bytes32[] calldata topics)
        external
        view
        returns (EthGetLogs[] memory logs);
    function getRawBlockHeader(uint256 blockNumber) external view returns (bytes memory rlpHeader);
    function setBlockhash(uint256 blockNumber, bytes32 blockHash) external;
    function assertEq(uint256 left, uint256 right) external pure;
    function assertEq(address left, address right) external pure;
    function assertEq(bytes32 left, bytes32 right) external pure;
    function assertGt(uint256 left, uint256 right) external pure;
    function expectRevert(bytes calldata revertData) external;
}
