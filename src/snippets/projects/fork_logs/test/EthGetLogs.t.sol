// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {ForkVm} from "./ForkVm.sol";

contract EthGetLogsTest {
    ForkVm constant vm = ForkVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    address constant WETH = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;

    // [!region get-logs]
    function testGetLogs() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"), 17623835);

        bytes32[] memory topics = new bytes32[](1);
        topics[0] = keccak256("Withdrawal(address,uint256)");

        // WETH withdrawals in one block.
        ForkVm.EthGetLogs[] memory logs = vm.eth_getLogs(block.number, block.number, WETH, topics);

        vm.assertEq(logs.length, 3);
        vm.assertEq(logs[0].emitter, WETH);
        vm.assertEq(logs[0].blockNumber, block.number);
        vm.assertEq(logs[0].topics[0], topics[0]);
        // `amount` is not indexed, so it is in the data.
        vm.assertGt(abi.decode(logs[0].data, (uint256)), 0);
    }

    // [!endregion get-logs]

    // An empty `topics` array matches every log of the target.
    function testNoTopicsMatchesAllLogs() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"), 17623835);
        vm.assertGt(vm.eth_getLogs(block.number, block.number, WETH, new bytes32[](0)).length, 3);
    }

    // `bytes32(0)` is matched literally. It does not skip a position.
    function testZeroTopicIsNotAWildcard() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"), 17623835);
        vm.assertEq(vm.eth_getLogs(block.number, block.number, WETH, new bytes32[](1)).length, 0);
    }

    function testMoreThanFourTopicsReverts() public {
        expectFailure("vm.eth_getLogs: topics array must contain at most 4 elements");
        this.getLogs(5);
    }

    function testNoForkReverts() public {
        expectFailure("vm.eth_getLogs: no active fork URL found");
        this.getLogs(0);
    }

    function getLogs(uint256 topicCount) external view {
        vm.eth_getLogs(1, 1, WETH, new bytes32[](topicCount));
    }

    function expectFailure(string memory message) internal {
        vm.expectRevert(abi.encodeWithSignature("CheatcodeError(string)", message));
    }
}
