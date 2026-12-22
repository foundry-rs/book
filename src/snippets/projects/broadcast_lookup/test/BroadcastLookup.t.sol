// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {BroadcastVm} from "../src/BroadcastVm.sol";

BroadcastVm constant vm = BroadcastVm(address(uint160(uint256(keccak256("hevm cheat code")))));

// Reads broadcast/Deploy.s.sol/31337/run-*.json, written by script/Deploy.s.sol.
contract BroadcastLookupTest {
    uint64 constant CHAIN_ID = 31337;
    address constant FIRST = 0x5FbDB2315678afecb367f032d93F642f64180aa3;
    address constant SECOND = 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512;

    // [!region get-deployment]
    function testGetDeployment() public view {
        // The most recent Counter deployment on chain 31337.
        address counter = vm.getDeployment("Counter", CHAIN_ID);
        vm.assertEq(counter, SECOND);

        // Without a chain ID, the test's current chain (31337) is used.
        vm.assertEq(vm.getDeployment("Counter"), SECOND);
    }

    // [!endregion get-deployment]

    // [!region get-deployments]
    function testGetDeployments() public view {
        address[] memory counters = vm.getDeployments("Counter", CHAIN_ID);

        // Newest first.
        vm.assertEq(counters.length, 2);
        vm.assertEq(counters[0], SECOND);
        vm.assertEq(counters[1], FIRST);
    }

    // [!endregion get-deployments]

    // [!region get-broadcast]
    function testGetBroadcast() public view {
        BroadcastVm.BroadcastTxSummary memory call =
            vm.getBroadcast("Counter", CHAIN_ID, BroadcastVm.BroadcastTxType.Call);

        // The increment() call on the first Counter.
        vm.assertEq(call.contractAddress, FIRST);
        vm.assertEq(call.blockNumber, 3);
        vm.assertTrue(call.success);
    }

    // [!endregion get-broadcast]

    // [!region get-broadcasts]
    function testGetBroadcasts() public view {
        BroadcastVm.BroadcastTxSummary[] memory creates =
            vm.getBroadcasts("Counter", CHAIN_ID, BroadcastVm.BroadcastTxType.Create);
        vm.assertEq(creates.length, 2);
        vm.assertEq(creates[0].contractAddress, SECOND);

        // Without a type, every transaction to or creating Counter is returned.
        BroadcastVm.BroadcastTxSummary[] memory all = vm.getBroadcasts("Counter", CHAIN_ID);
        vm.assertEq(all.length, 3);
        vm.assertEq(uint256(all[0].txType), uint256(BroadcastVm.BroadcastTxType.Call));
        vm.assertEq(all[0].blockNumber, 3);
        vm.assertEq(all[2].blockNumber, 1);
    }
    // [!endregion get-broadcasts]
}
