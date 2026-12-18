// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";

contract ForkDependenciesTest is Test {
    address constant MAINNET_WETH = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;
    address constant OPTIMISM_WETH = 0x4200000000000000000000000000000000000006;

    error UnsupportedChain(uint256 chainId);

    function test_SelectDependencyByChain() public {
        uint256 mainnetFork = vm.createFork(vm.envString("MAINNET_RPC_URL"));
        uint256 optimismFork = vm.createFork(vm.envString("OPTIMISM_RPC_URL"));

        vm.selectFork(mainnetFork);
        assertEq(wethForActiveFork(), MAINNET_WETH);

        vm.selectFork(optimismFork);
        assertEq(wethForActiveFork(), OPTIMISM_WETH);

        vm.selectFork(mainnetFork);
        assertEq(wethForActiveFork(), MAINNET_WETH);
    }

    function wethForActiveFork() internal view returns (address) {
        uint256 chainId = vm.getChainId();
        if (chainId == 1) return MAINNET_WETH;
        if (chainId == 10) return OPTIMISM_WETH;
        revert UnsupportedChain(chainId);
    }
}
