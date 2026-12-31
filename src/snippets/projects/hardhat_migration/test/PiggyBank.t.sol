// [!region setup]
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Test} from "forge-std/Test.sol";
import {PiggyBank} from "../contracts/PiggyBank.sol";

contract PiggyBankTest is Test {
    uint256 constant LOCK_DURATION = 7 days;

    PiggyBank piggyBank;
    address owner = makeAddr("owner");
    address alice = makeAddr("alice");

    function setUp() public {
        vm.prank(owner);
        piggyBank = new PiggyBank(LOCK_DURATION);
        vm.deal(alice, 1 ether);
    }

    // [!endregion setup]

    // [!region owner]
    function test_SetsOwnerAndUnlockTime() public view {
        assertEq(piggyBank.owner(), owner);
        assertEq(piggyBank.unlockTime(), block.timestamp + LOCK_DURATION);
    }

    // [!endregion owner]

    // [!region deposit]
    function test_AcceptsDepositFromAnyone() public {
        vm.expectEmit(address(piggyBank));
        emit PiggyBank.Deposited(alice, 1 ether);

        vm.prank(alice);
        piggyBank.deposit{value: 1 ether}();

        assertEq(address(piggyBank).balance, 1 ether);
    }

    // [!endregion deposit]

    // [!region early]
    function test_RevertWhen_OwnerWithdrawsEarly() public {
        vm.expectRevert(abi.encodeWithSelector(PiggyBank.StillLocked.selector, piggyBank.unlockTime()));
        vm.prank(owner);
        piggyBank.withdraw();
    }

    // [!endregion early]

    // [!region not_owner]
    function test_RevertWhen_CallerIsNotOwner() public {
        vm.warp(piggyBank.unlockTime());

        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice));
        vm.prank(alice);
        piggyBank.withdraw();
    }

    // [!endregion not_owner]

    // [!region pays]
    function test_PaysOwnerAfterUnlockTime() public {
        vm.prank(alice);
        piggyBank.deposit{value: 1 ether}();
        vm.warp(piggyBank.unlockTime());

        vm.prank(owner);
        piggyBank.withdraw();

        assertEq(owner.balance, 1 ether);
    }

    // [!endregion pays]

    // [!region fuzz]
    function testFuzz_PaysOwnerEveryDeposit(uint96 amount) public {
        vm.deal(alice, amount);
        vm.prank(alice);
        piggyBank.deposit{value: amount}();
        vm.warp(piggyBank.unlockTime());

        vm.prank(owner);
        piggyBank.withdraw();

        assertEq(owner.balance, amount);
    }
    // [!endregion fuzz]
}
