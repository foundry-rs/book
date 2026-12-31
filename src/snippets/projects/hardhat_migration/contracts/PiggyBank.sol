// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @notice Anyone can pay in. Only the owner can withdraw, and only after the lock ends.
contract PiggyBank is Ownable {
    uint256 public immutable unlockTime;

    event Deposited(address indexed from, uint256 amount);
    event Withdrawn(uint256 amount);

    error StillLocked(uint256 unlockTime);
    error TransferFailed();

    constructor(uint256 lockDuration) Ownable(msg.sender) {
        unlockTime = block.timestamp + lockDuration;
    }

    function deposit() external payable {
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw() external onlyOwner {
        if (block.timestamp < unlockTime) revert StillLocked(unlockTime);

        uint256 amount = address(this).balance;
        emit Withdrawn(amount);

        (bool success,) = msg.sender.call{value: amount}("");
        if (!success) revert TransferFailed();
    }
}
