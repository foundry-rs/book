// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {FfiVm} from "./FfiVm.sol";

contract TryFfiTest {
    FfiVm constant vm = FfiVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // [!region try-ffi]
    function testTryFfi() public {
        string[] memory inputs = new string[](3);
        inputs[0] = "bash";
        inputs[1] = "-c";
        inputs[2] = "echo partial; echo 'not found' >&2; exit 3";

        FfiVm.FfiResult memory result = vm.tryFfi(inputs);

        vm.assertEq(result.exitCode, 3);
        vm.assertEq(string(result.stdout), "partial");
        vm.assertEq(string(result.stderr), "not found\n");
    }

    // [!endregion try-ffi]

    // `ffi` reverts for the same exit code.
    function testFfiRevertsOnFailure() public {
        vm.expectRevert(
            abi.encodeWithSignature(
                "CheatcodeError(string)",
                "vm.ffi: ffi command [\"bash\", \"-c\", \"echo oops >&2; exit 3\"] exited with code 3. stderr: oops\n"
            )
        );
        this.ffi("echo oops >&2; exit 3");
    }

    // Only stdout is hex-decoded.
    function testHexOutput() public {
        FfiVm.FfiResult memory result = this.tryFfi("echo 0x1234; echo 0x1234 >&2");
        vm.assertEq(result.stdout, hex"1234");
        vm.assertEq(string(result.stderr), "0x1234\n");
    }

    // A program that cannot be started still reverts.
    function testMissingProgramReverts() public {
        string[] memory inputs = new string[](1);
        inputs[0] = "no-such-program";

        vm.expectRevert();
        this.run(inputs);
    }

    function run(string[] calldata inputs) external {
        vm.tryFfi(inputs);
    }

    function ffi(string calldata command) external returns (bytes memory) {
        return vm.ffi(bash(command));
    }

    function tryFfi(string calldata command) external returns (FfiVm.FfiResult memory) {
        return vm.tryFfi(bash(command));
    }

    function bash(string calldata command) internal pure returns (string[] memory inputs) {
        inputs = new string[](3);
        inputs[0] = "bash";
        inputs[1] = "-c";
        inputs[2] = command;
    }
}
