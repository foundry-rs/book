// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {EnvVm} from "./EnvVm.sol";

EnvVm constant vm = EnvVm(address(uint160(uint256(keccak256("hevm cheat code")))));

contract EnvExistsTest {
    // [!region env-exists]
    function testEnvExists() public {
        vm.assertFalse(vm.envExists("ENV_EXISTS_EXAMPLE"));

        vm.setEnv("ENV_EXISTS_EXAMPLE", "1");
        vm.assertTrue(vm.envExists("ENV_EXISTS_EXAMPLE"));
    }

    // [!endregion env-exists]

    // [!region env-exists-empty]
    function testEnvExistsEmptyValue() public {
        // A variable set to an empty string exists.
        vm.setEnv("ENV_EXISTS_EMPTY", "");
        vm.assertTrue(vm.envExists("ENV_EXISTS_EMPTY"));
    }
    // [!endregion env-exists-empty]
}
