// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {GasPriceVm} from "./GasPriceVm.sol";
import {FeeQuoter} from "../src/FeeQuoter.sol";

GasPriceVm constant vm = GasPriceVm(address(uint160(uint256(keccak256("hevm cheat code")))));

contract NextCallGasPriceTest {
    FeeQuoter quoter;

    function setUp() public {
        quoter = new FeeQuoter();
    }

    // [!region next-call-gas-price]
    function testNextCallOnly() public {
        uint256 previous = tx.gasprice;

        vm.nextCallGasPrice(2 gwei);
        // The next call runs at 2 gwei.
        vm.assertEq(quoter.quote(21_000), 21_000 * 2 gwei);
        // The call after it, and the test itself, are back at the previous price.
        vm.assertEq(quoter.quote(21_000), 21_000 * previous);
        vm.assertEq(tx.gasprice, previous);
    }
    // [!endregion next-call-gas-price]

    // [!region restored-after-revert]
    function testRestoredAfterRevert() public {
        uint256 previous = tx.gasprice;

        vm.nextCallGasPrice(2 gwei);
        try quoter.quoteAndRevert(21_000) {} catch {}
        vm.assertEq(tx.gasprice, previous);
    }
    // [!endregion restored-after-revert]

    // [!region tx-gas-price-wins]
    function testTxGasPriceWins() public {
        vm.txGasPrice(5 gwei);
        vm.nextCallGasPrice(2 gwei);
        // vm.txGasPrice, set before the call, takes precedence and persists.
        vm.assertEq(quoter.quote(1), 5 gwei);
        vm.assertEq(tx.gasprice, 5 gwei);
    }
    // [!endregion tx-gas-price-wins]
}
