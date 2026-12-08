// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {ArtifactVm} from "./ArtifactVm.sol";
import {Counter} from "../src/Counter.sol";
import {Token} from "../src/Token.sol";

contract ArtifactPathTest {
    ArtifactVm constant vm = ArtifactVm(address(uint160(uint256(keccak256("hevm cheat code")))));

    // [!region by-code]
    function testGetArtifactPathByCode() public view {
        string memory path = vm.getArtifactPathByCode(type(Counter).creationCode);

        // An absolute path to the artifact JSON file in the `out` directory.
        vm.assertEq(path, string.concat(vm.projectRoot(), "/out/Counter.sol/Counter.json"));
    }
    // [!endregion by-code]

    // [!region by-code-args]
    function testGetArtifactPathByCodeWithArgs() public view {
        // Creation code followed by ABI-encoded constructor arguments.
        bytes memory code = abi.encodePacked(type(Token).creationCode, abi.encode(address(this), 1000));

        vm.assertEq(
            vm.getArtifactPathByCode(code), string.concat(vm.projectRoot(), "/out/Token.sol/Token.json")
        );
    }
    // [!endregion by-code-args]

    // [!region by-deployed-code]
    function testGetArtifactPathByDeployedCode() public {
        Counter counter = new Counter();

        string memory path = vm.getArtifactPathByDeployedCode(address(counter).code);
        vm.assertEq(path, string.concat(vm.projectRoot(), "/out/Counter.sol/Counter.json"));

        // Deploy a fresh copy of the contract found at `counter`.
        address copy = vm.deployCode(path);
        vm.assertEq(copy.code, address(counter).code);
    }
    // [!endregion by-deployed-code]

    // [!region by-deployed-code-immutable]
    function testGetArtifactPathByDeployedCodeWithImmutable() public {
        // The deployed code holds the `owner` immutable, which the artifact does not.
        Token token = new Token(address(this), 1000);

        vm.assertEq(
            vm.getArtifactPathByDeployedCode(address(token).code),
            string.concat(vm.projectRoot(), "/out/Token.sol/Token.json")
        );
    }
    // [!endregion by-deployed-code-immutable]

    // [!region no-match]
    function testNoMatchingArtifact() public {
        vm.expectRevert(
            abi.encodeWithSignature(
                "CheatcodeError(string)", "vm.getArtifactPathByCode: no matching artifact found"
            )
        );
        this.lookUp(hex"6001600155");
    }

    function lookUp(bytes calldata code) external view returns (string memory) {
        return vm.getArtifactPathByCode(code);
    }
    // [!endregion no-match]
}
