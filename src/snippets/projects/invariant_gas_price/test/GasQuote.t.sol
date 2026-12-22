// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract GasQuote {
    uint256 public lastQuote;

    function update() external {
        lastQuote = 50_000 * tx.gasprice;
    }
}

contract GasQuoteTest {
    GasQuote internal quote;

    function setUp() public {
        quote = new GasQuote();
    }

    function invariant_quoteFitsBudget() public view {
        require(quote.lastQuote() <= 0.0015 ether, "quote exceeds budget");
    }
}
