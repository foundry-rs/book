// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script, console} from "forge-std/Script.sol";
import {PiggyBank} from "../contracts/PiggyBank.sol";

contract DeployPiggyBank is Script {
    function run() external returns (PiggyBank piggyBank) {
        uint256 lockDuration = vm.envOr("LOCK_DURATION", uint256(7 days));

        vm.startBroadcast();
        piggyBank = new PiggyBank(lockDuration);
        vm.stopBroadcast();

        console.log("PiggyBank:", address(piggyBank));
    }
}
