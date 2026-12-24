// SPDX-License-Identifier: MIT
pragma solidity =0.7.6;

library CounterLib {
    function increment(uint256 value) public pure returns (uint256) {
        return value + 1;
    }
}

contract LinkedCounter {
    uint256 public value;

    constructor(uint256 initialValue) {
        value = initialValue;
    }

    function increment() external view returns (uint256) {
        return CounterLib.increment(value);
    }
}
