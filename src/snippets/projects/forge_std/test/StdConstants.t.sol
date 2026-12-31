// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

// [!region example]
import {Test} from "forge-std/Test.sol";
import {StdConstants} from "forge-std/StdConstants.sol";

library Pranks {
    function prankDefaultSender() internal {
        StdConstants.VM.prank(StdConstants.DEFAULT_SENDER);
    }
}

contract Echo {
    function sender() external view returns (address) {
        return msg.sender;
    }
}

contract StdConstantsTest is Test {
    function test_prankDefaultSender() public {
        Echo echo = new Echo();

        Pranks.prankDefaultSender();

        assertEq(echo.sender(), StdConstants.DEFAULT_SENDER);
        // The first contract that a test contract deploys always has this address.
        assertEq(address(echo), StdConstants.DEFAULT_TEST_CONTRACT);
    }
}
// [!endregion example]
