// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {RecordVm} from "./RecordVm.sol";
import {NumsContract} from "../src/NumsContract.sol";

contract StopRecordTest {
    RecordVm constant vm = RecordVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    NumsContract numsContract;

    function setUp() public {
        numsContract = new NumsContract();
    }

    // [!region stop-record]
    function testStopRecord() public {
        vm.record();
        numsContract.num2(); // reads slot 1
        vm.stopRecord();

        numsContract.setNum1(5); // writes slot 0, but recording has stopped

        (bytes32[] memory reads, bytes32[] memory writes) = vm.accesses(address(numsContract));

        // The read made before `stopRecord` is kept.
        vm.assertEq(reads.length, 1);
        vm.assertEq(uint256(reads[0]), 1);
        // The write made after `stopRecord` is not counted.
        vm.assertEq(writes.length, 0);
    }
    // [!endregion stop-record]

    // [!region record-again]
    function testRecordAgainClears() public {
        vm.record();
        numsContract.num2(); // reads slot 1
        vm.stopRecord();

        // Calling `record` again clears the data recorded so far.
        vm.record();
        numsContract.setNum1(5); // writes slot 0

        (bytes32[] memory reads, bytes32[] memory writes) = vm.accesses(address(numsContract));

        // Only slot 0 is left: the write also counts as a read.
        vm.assertEq(reads.length, 1);
        vm.assertEq(uint256(reads[0]), 0);
        vm.assertEq(writes.length, 1);
        vm.assertEq(uint256(writes[0]), 0);
    }
    // [!endregion record-again]
}
