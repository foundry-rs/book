// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {AssertVm} from "./AssertVm.sol";

contract AssertionsTest {
    AssertVm constant vm = AssertVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // [!region comparisons]
    function testComparisons() public view {
        uint256 balance = 60;

        vm.assertTrue(balance != 0);
        vm.assertFalse(balance == 0, "balance is empty");
        vm.assertEq(balance, 60);
        vm.assertNotEq(address(this), msg.sender);
        vm.assertGt(balance, 59);
        vm.assertGe(balance, 60);
        vm.assertLt(balance, 61);
        vm.assertLe(balance, 60);
        vm.assertGt(int256(-1), int256(-2));
    }

    // [!endregion comparisons]

    // [!region approx]
    function testApproxEq() public pure {
        // At most 5 apart.
        vm.assertApproxEqAbs(uint256(95), uint256(100), 5);
        vm.assertApproxEqAbs(int256(-2), int256(3), 5);

        // At most 1% of `right` apart: 1e18 is 100%, so 0.01e18 is 1%.
        vm.assertApproxEqRel(uint256(99 ether), uint256(100 ether), 0.01e18);
    }

    // [!endregion approx]

    // [!region approx-rel-order]
    function testApproxEqRelIsRelativeToRight() public {
        // |150 - 100| is 33.3% of 150, but 50% of 100.
        vm.assertApproxEqRel(uint256(100), uint256(150), 0.4e18);

        expectFailure(
            "assertion failed: 150 !~= 100 (max delta: 40.0000000000000000%, real delta: 50.0000000000000000%)"
        );
        this.approxEqRel(150, 100, 0.4e18);
    }
    // [!endregion approx-rel-order]

    function testApproxEqRelZeroRight() public {
        vm.assertApproxEqRel(uint256(0), uint256(0), 0);

        expectFailure("assertion failed: 1 !~= 0 (max delta: 100.0000000000000000%, real delta: undefined)");
        this.approxEqRel(1, 0, 1e18);
    }

    // [!region messages]
    function testAssertionMessages() public {
        expectFailure("assertion failed: 1 != 2");
        this.eq(1, 2);

        // A custom message replaces "assertion failed".
        expectFailure("wrong total: 1 != 2");
        this.eqWithMessage(1, 2, "wrong total");

        // The `Decimal` variants scale the values in the message.
        expectFailure("assertion failed: 1.500000 != 2.000000");
        this.eqDecimal(1.5e6, 2e6, 6);
    }

    function expectFailure(string memory message) internal {
        vm.expectRevert(abi.encodeWithSignature("CheatcodeError(string)", message));
    }

    // [!endregion messages]

    // [!region caught]
    function testCaughtFailurePasses() public view {
        // The failed assertion reverts the inner call only, so this test passes.
        try this.eq(1, 2) {
            revert("unreachable");
        } catch {}
    }

    // [!endregion caught]

    // `assertTrue` and `assertFalse` have no values to print.
    function testAssertTrueMessages() public {
        expectFailure("assertion failed");
        this.isTrue(false);

        expectFailure("not enabled");
        this.isTrueWithMessage(false, "not enabled");
    }

    // Each message shows the relation that held, which is the opposite of the one asserted.
    function testInverseOperators() public {
        expectFailure("assertion failed: 1 <= 2");
        this.gt(1, 2);
        expectFailure("assertion failed: 1 < 2");
        this.ge(1, 2);
        expectFailure("assertion failed: 2 >= 1");
        this.lt(2, 1);
        expectFailure("assertion failed: 2 > 1");
        this.le(2, 1);
        expectFailure("assertion failed: [1, 2] == [1, 2]");
        this.notEqArray();
    }

    function testDecimalVariants() public {
        vm.assertEqDecimal(1e6, 1e6, 6);
        vm.assertNotEqDecimal(1e6, 2e6, 6);
        vm.assertGtDecimal(2e6, 1e6, 6);
        vm.assertGeDecimal(2e6, 2e6, 6);
        vm.assertLtDecimal(1e6, 2e6, 6);
        vm.assertLeDecimal(2e6, 2e6, 6);
        vm.assertApproxEqAbsDecimal(1e6, 1.1e6, 0.1e6, 6);
        vm.assertApproxEqRelDecimal(0.99e6, 1e6, 0.01e18, 6);

        // The delta of `assertApproxEqAbsDecimal` is scaled too.
        expectFailure("assertion failed: 1.000000 !~= 2.000000 (max delta: 0.500000, real delta: 1.000000)");
        this.approxEqAbsDecimal(1e6, 2e6, 0.5e6, 6);
        expectFailure(
            "assertion failed: 1.000000 !~= 2.000000 (max delta: 10.0000000000000000%, real delta: 50.0000000000000000%)"
        );
        this.approxEqRelDecimal(1e6, 2e6, 0.1e18, 6);
    }

    function isTrue(bool condition) external pure {
        vm.assertTrue(condition);
    }

    function isTrueWithMessage(bool condition, string calldata err) external pure {
        vm.assertTrue(condition, err);
    }

    function eq(uint256 left, uint256 right) external pure {
        vm.assertEq(left, right);
    }

    function eqWithMessage(uint256 left, uint256 right, string calldata err) external pure {
        vm.assertEq(left, right, err);
    }

    function eqDecimal(uint256 left, uint256 right, uint256 decimals) external pure {
        vm.assertEqDecimal(left, right, decimals);
    }

    function gt(uint256 left, uint256 right) external pure {
        vm.assertGt(left, right);
    }

    function ge(uint256 left, uint256 right) external pure {
        vm.assertGe(left, right);
    }

    function lt(uint256 left, uint256 right) external pure {
        vm.assertLt(left, right);
    }

    function le(uint256 left, uint256 right) external pure {
        vm.assertLe(left, right);
    }

    function notEqArray() external pure {
        uint256[] memory values = new uint256[](2);
        values[0] = 1;
        values[1] = 2;
        vm.assertNotEq(values, values);
    }

    function approxEqRel(uint256 left, uint256 right, uint256 maxPercentDelta) external pure {
        vm.assertApproxEqRel(left, right, maxPercentDelta);
    }

    function approxEqAbsDecimal(uint256 left, uint256 right, uint256 maxDelta, uint256 decimals) external pure {
        vm.assertApproxEqAbsDecimal(left, right, maxDelta, decimals);
    }

    function approxEqRelDecimal(uint256 left, uint256 right, uint256 maxPercentDelta, uint256 decimals) external pure {
        vm.assertApproxEqRelDecimal(left, right, maxPercentDelta, decimals);
    }
}
