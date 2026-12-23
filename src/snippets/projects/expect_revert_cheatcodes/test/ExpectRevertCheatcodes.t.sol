// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface Vm {
    function expectRevert(bytes calldata revertData) external;
    function prank(address msgSender) external;
}

// [!region prank]
contract OwnerOnly {
    error NotOwner(address caller);

    address public immutable owner = msg.sender;

    function restricted() external view {
        if (msg.sender != owner) revert NotOwner(msg.sender);
    }
}

contract ExpectRevertCheatcodesTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function testPrankAfterExpectRevert() public {
        OwnerOnly target = new OwnerOnly();
        address alice = address(0xA11CE);

        vm.expectRevert(abi.encodeWithSelector(OwnerOnly.NotOwner.selector, alice));
        vm.prank(alice);
        target.restricted();
    }
}
// [!endregion prank]
