// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {InitcodeVm} from "./InitcodeVm.sol";
import {Token} from "../src/Token.sol";

contract Factory {
    function deploy(address owner) external returns (Token) {
        return new Token(owner, 1000);
    }
}

contract InterceptInitcodeTest {
    InitcodeVm constant vm = InitcodeVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // [!region intercept]
    function testInterceptInitcode() public {
        bytes memory initcode;

        vm.interceptInitcode();
        try new Token(address(this), 1000) {
            revert("not intercepted");
        } catch (bytes memory interceptedInitcode) {
            initcode = interceptedInitcode;
        }

        // The creation code followed by the ABI-encoded constructor arguments.
        vm.assertEq(initcode, abi.encodePacked(type(Token).creationCode, abi.encode(address(this), 1000)));

        // Predict the CREATE2 address, then deploy for real.
        bytes32 salt = bytes32(uint256(1));
        address predicted = vm.computeCreate2Address(salt, keccak256(initcode), address(this));
        vm.assertEq(address(new Token{salt: salt}(address(this), 1000)), predicted);
    }
    // [!endregion intercept]

    function testInterceptCreate2() public {
        vm.interceptInitcode();
        try new Token{salt: bytes32(uint256(1))}(address(this), 1000) {
            revert("not intercepted");
        } catch (bytes memory initcode) {
            vm.assertEq(initcode, abi.encodePacked(type(Token).creationCode, abi.encode(address(this), 1000)));
        }
    }

    // The next creation is intercepted at any call depth, and the initcode bubbles up as revert data.
    function testInterceptThroughFactory() public {
        Factory factory = new Factory();

        vm.interceptInitcode();
        try factory.deploy(address(this)) {
            revert("not intercepted");
        } catch (bytes memory initcode) {
            vm.assertEq(initcode, abi.encodePacked(type(Token).creationCode, abi.encode(address(this), 1000)));
        }

        // Only one creation is intercepted.
        vm.assertEq(factory.deploy(address(this)).supply(), 1000);
    }

    function testInterceptTwiceReverts() public {
        vm.interceptInitcode();
        vm.expectRevert(
            abi.encodeWithSignature(
                "CheatcodeError(string)", "vm.interceptInitcode: vm.interceptInitcode() has already been called"
            )
        );
        this.intercept();
    }

    function testNonceUnchanged() public {
        uint64 nonce = vm.getNonce(address(this));
        vm.interceptInitcode();
        try new Token(address(this), 1000) {} catch {}
        vm.assertEq(vm.getNonce(address(this)), nonce);
    }

    function intercept() external {
        vm.interceptInitcode();
    }
}
