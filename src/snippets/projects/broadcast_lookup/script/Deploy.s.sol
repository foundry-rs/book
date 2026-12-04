// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {BroadcastVm} from "../src/BroadcastVm.sol";
import {Counter} from "../src/Counter.sol";

contract Deploy {
    BroadcastVm constant vm = BroadcastVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external {
        vm.startBroadcast();
        Counter first = new Counter();
        Counter second = new Counter();
        first.increment();
        vm.stopBroadcast();

        vm.label(address(first), "first-counter");
        vm.label(address(second), "second-counter");
    }
}
