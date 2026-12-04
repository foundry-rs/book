// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {BroadcastVm} from "../src/BroadcastVm.sol";

BroadcastVm constant vm = BroadcastVm(address(uint160(uint256(keccak256("hevm cheat code")))));

// Reads broadcast/Deploy.s.sol/31337/run-*.json, written by script/Deploy.s.sol.
contract DeploymentByLabelTest {
    address constant FIRST = 0x5FbDB2315678afecb367f032d93F642f64180aa3;

    // getDeploymentByLabel is not in v1.10.1, so skip these tests on stable releases.
    function setUp() public {
        vm.skip(!vm.foundryVersionAtLeast("1.10.2"));
    }

    // [!region get-deployment-by-label]
    function testGetDeploymentByLabel() public view {
        // Both deployments are Counter, so getDeployment("Counter") returns only the second one.
        // The labels set in the script tell them apart.
        vm.assertEq(vm.getDeploymentByLabel("first-counter"), FIRST);
        vm.assertEq(vm.getDeploymentByLabel("first-counter", 31337), FIRST);
    }
    // [!endregion get-deployment-by-label]

    function testUnknownLabelReverts() public {
        vm.expectRevert(
            bytes(
                "vm.getDeploymentByLabel: no deployment labeled \"missing\" on chain 31337; "
                "use getDeployment for contract names"
            )
        );
        this.lookup("missing");
    }

    function lookup(string calldata label) external view returns (address) {
        return vm.getDeploymentByLabel(label);
    }
}
