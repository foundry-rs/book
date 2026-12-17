// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract FeeQuoter {
    /// Quotes the cost in wei of `gasUnits` at the gas price of the call.
    function quote(uint256 gasUnits) external view returns (uint256) {
        return gasUnits * tx.gasprice;
    }

    /// Reverts after reading the gas price.
    function quoteAndRevert(uint256 gasUnits) external view returns (uint256) {
        require(gasUnits * tx.gasprice == 0, "nonzero quote");
        return 0;
    }
}
