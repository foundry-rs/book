// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface VerbosityVm {
    function verbosity() external view returns (uint8 level);
    function assertEq(uint256 left, uint256 right) external pure;
    function toString(uint256 value) external pure returns (string memory);
}

contract VerbosityTest {
    VerbosityVm constant vm = VerbosityVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    event log_string(string);

    // [!region gated]
    function test_logOnlyWhenVerbose() public {
        uint256 total = 3 + 4;

        // Printed with `forge test -vv` or higher; skipped at the default level.
        if (vm.verbosity() >= 2) {
            emit log_string(string.concat("total = ", vm.toString(total)));
        }

        vm.assertEq(total, 7);
    }
    // [!endregion gated]
}
