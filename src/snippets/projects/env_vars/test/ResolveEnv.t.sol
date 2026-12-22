// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {EnvVm} from "./EnvVm.sol";

EnvVm constant vm = EnvVm(address(uint160(uint256(keccak256("hevm cheat code")))));

contract ResolveEnvTest {
    // [!region resolve-env]
    function testResolveEnv() public {
        vm.setEnv("RESOLVE_ENV_HOST", "localhost");
        vm.setEnv("RESOLVE_ENV_PORT", "8545");

        string memory url = vm.resolveEnv("http://${RESOLVE_ENV_HOST}:${ RESOLVE_ENV_PORT }");
        vm.assertEq(url, "http://localhost:8545");
    }

    // [!endregion resolve-env]

    // [!region resolve-env-bare]
    function testResolveEnvKeepsBareDollar() public {
        vm.setEnv("RESOLVE_ENV_HOST", "localhost");

        // Only ${...} placeholders are replaced. A bare $NAME is left as it is.
        vm.assertEq(vm.resolveEnv("$RESOLVE_ENV_HOST"), "$RESOLVE_ENV_HOST");
    }

    // [!endregion resolve-env-bare]

    // [!region resolve-env-missing]
    function testResolveEnvRevertsWhenMissing() public {
        vm.expectRevert(
            bytes("vm.resolveEnv: failed to resolve env var: environment variable `RESOLVE_ENV_MISSING` not found")
        );
        this.resolve("${RESOLVE_ENV_MISSING}");
    }

    function resolve(string calldata input) external returns (string memory) {
        return vm.resolveEnv(input);
    }
    // [!endregion resolve-env-missing]

    function testResolveEnvWithoutPlaceholders() public {
        vm.assertEq(vm.resolveEnv("no placeholders"), "no placeholders");
    }

    function testResolveEnvEmptyValue() public {
        vm.setEnv("RESOLVE_ENV_EMPTY", "");
        vm.assertEq(vm.resolveEnv("a${RESOLVE_ENV_EMPTY}b"), "ab");
    }

    function testResolvedValueIsNotResolvedAgain() public {
        vm.setEnv("RESOLVE_ENV_OUTER", "${RESOLVE_ENV_INNER}");
        vm.assertEq(vm.resolveEnv("${RESOLVE_ENV_OUTER}"), "${RESOLVE_ENV_INNER}");
    }
}
