// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

// [!region example]
import {Test, StdStyle, console} from "forge-std/Test.sol";

contract StdStyleTest is Test {
    function test_styles() public pure {
        console.log(StdStyle.green("passed"));
        console.log(StdStyle.bold(StdStyle.red(uint256(42))));

        assertEq(StdStyle.red("error"), "\u001b[91merror\u001b[0m");
    }
}
// [!endregion example]
