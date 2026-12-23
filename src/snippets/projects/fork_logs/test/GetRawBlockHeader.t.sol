// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {ForkVm} from "./ForkVm.sol";

contract GetRawBlockHeaderTest {
    ForkVm constant vm = ForkVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // [!region get-raw-block-header]
    function testGetRawBlockHeader() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"), 22985278);

        bytes memory header = vm.getRawBlockHeader(block.number - 1);

        // The block hash is the hash of the RLP-encoded header.
        vm.assertEq(keccak256(header), blockhash(block.number - 1));
    }

    // [!endregion get-raw-block-header]

    // The header is read from the endpoint, so it ignores changes made in the test.
    function testIgnoresLocalChanges() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"), 22985278);

        bytes32 hash = blockhash(block.number - 1);
        vm.setBlockhash(block.number - 1, bytes32(uint256(1)));

        vm.assertEq(blockhash(block.number - 1), bytes32(uint256(1)));
        vm.assertEq(keccak256(vm.getRawBlockHeader(block.number - 1)), hash);
    }

    // Blocks after the fork block are served too, if the chain has them.
    function testBlockAfterFork() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"), 22985277);
        vm.assertEq(
            keccak256(vm.getRawBlockHeader(22985278)),
            0x492419d85d2817f50577807a287742fbdcaae00ce89f2ea885e419ee4493b00f
        );
    }

    function testMissingBlockReverts() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"), 22985278);
        expectFailure("vm.getRawBlockHeader: block 9999999999 not found");
        this.getRawBlockHeader(9999999999);
    }

    function testNoForkReverts() public {
        expectFailure("vm.getRawBlockHeader: no active fork URL found");
        this.getRawBlockHeader(1);
    }

    function getRawBlockHeader(uint256 blockNumber) external view {
        vm.getRawBlockHeader(blockNumber);
    }

    function expectFailure(string memory message) internal {
        vm.expectRevert(abi.encodeWithSignature("CheatcodeError(string)", message));
    }
}
