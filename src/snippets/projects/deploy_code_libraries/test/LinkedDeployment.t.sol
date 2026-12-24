// SPDX-License-Identifier: MIT
pragma solidity =0.8.30;

import {Test} from "forge-std/Test.sol";

interface ILinkedCounter {
    function increment() external view returns (uint256);
}

contract LinkedDeploymentTest is Test {
    function testDeployArtifact() public {
        address deployed = deployCode("LinkedCounter.sol:LinkedCounter", abi.encode(uint256(41)));
        assertEq(ILinkedCounter(deployed).increment(), 42);
    }
}
