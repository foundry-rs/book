// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

// [!region example]
import {Test} from "forge-std/Test.sol";
import {StdConfig} from "forge-std/StdConfig.sol";
import {LibVariable, Variable} from "forge-std/LibVariable.sol";

contract LibVariableTest is Test {
    StdConfig config;

    function setUp() public {
        config = new StdConfig("./config.toml", false);
    }

    function test_casts() public view {
        assertEq(config.get(31337, "limit").toUint16(), 1000);
        assertEq(config.get(31337, "admins").toAddressArray().length, 1);
    }

    function test_rejectsValuesThatDoNotFit() public {
        Variable memory limit = config.get(31337, "limit");

        vm.expectRevert(abi.encodeWithSelector(LibVariable.UnsafeCast.selector, "value does not fit in 'uint8'"));
        this.castToUint8(limit);
    }

    function castToUint8(Variable memory value) external pure returns (uint8) {
        return value.toUint8();
    }
}
// [!endregion example]
