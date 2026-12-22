// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract NumsContract {
    uint256 public num1 = 100; // slot 0
    uint256 public num2 = 200; // slot 1

    function setNum1(uint256 value) external {
        num1 = value;
    }
}
