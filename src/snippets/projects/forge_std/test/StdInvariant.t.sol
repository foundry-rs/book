// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

// [!region example]
import {Test} from "forge-std/Test.sol";

contract Counter {
    uint256 public increments;
    uint256 public count;

    function increment() external {
        increments++;
        count++;
    }

    function reset() external {
        increments = 0;
        count = 0;
    }

    function breakInvariant() external {
        count = increments + 1;
    }
}

contract CounterInvariantTest is Test {
    Counter counter;

    function setUp() public {
        counter = new Counter();

        // Only fuzz these two functions, so `breakInvariant` is never called.
        bytes4[] memory selectors = new bytes4[](2);
        selectors[0] = Counter.increment.selector;
        selectors[1] = Counter.reset.selector;
        targetSelector(FuzzSelector({addr: address(counter), selectors: selectors}));
    }

    function invariant_countMatchesIncrements() public view {
        assertEq(counter.count(), counter.increments());
    }
}
// [!endregion example]
