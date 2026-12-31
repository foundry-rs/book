// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

// [!region example]
import {Test} from "forge-std/Test.sol";

contract Vault {}

contract StdUtilsTest is Test {
    function testFuzz_bound(uint256 amount) public pure {
        amount = bound(amount, 1, 100);

        assertGe(amount, 1);
        assertLe(amount, 100);
    }

    function test_hashInitCode() public {
        bytes32 salt = keccak256("vault");
        address expected = vm.computeCreate2Address(salt, hashInitCode(type(Vault).creationCode), address(this));

        assertEq(address(new Vault{salt: salt}()), expected);
    }
}
// [!endregion example]
