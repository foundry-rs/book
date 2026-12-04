// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface BroadcastVm {
    enum BroadcastTxType {
        Call,
        Create,
        Create2
    }

    struct BroadcastTxSummary {
        bytes32 txHash;
        BroadcastTxType txType;
        address contractAddress;
        uint64 blockNumber;
        bool success;
    }

    function startBroadcast() external;
    function stopBroadcast() external;
    function label(address account, string calldata newLabel) external;

    function getBroadcast(string calldata contractName, uint64 chainId, BroadcastTxType txType)
        external
        view
        returns (BroadcastTxSummary memory);
    function getBroadcasts(string calldata contractName, uint64 chainId, BroadcastTxType txType)
        external
        view
        returns (BroadcastTxSummary[] memory);
    function getBroadcasts(string calldata contractName, uint64 chainId)
        external
        view
        returns (BroadcastTxSummary[] memory);
    function getDeployment(string calldata contractName) external view returns (address deployedAddress);
    function getDeployment(string calldata contractName, uint64 chainId) external view returns (address deployedAddress);
    function getDeployments(string calldata contractName, uint64 chainId)
        external
        view
        returns (address[] memory deployedAddresses);
    function getDeploymentByLabel(string calldata label) external view returns (address deployedAddress);
    function getDeploymentByLabel(string calldata label, uint64 chainId) external view returns (address deployedAddress);

    function foundryVersionAtLeast(string calldata version) external view returns (bool);
    function skip(bool skipTest) external;
    function expectRevert(bytes calldata revertData) external;
    function assertEq(uint256 left, uint256 right) external pure;
    function assertEq(address left, address right) external pure;
    function assertTrue(bool condition) external pure;
}
