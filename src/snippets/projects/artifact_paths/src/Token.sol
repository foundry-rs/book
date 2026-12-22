// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract Token {
    address public immutable owner;
    uint256 public totalSupply;

    constructor(address owner_, uint256 totalSupply_) {
        owner = owner_;
        totalSupply = totalSupply_;
    }
}
