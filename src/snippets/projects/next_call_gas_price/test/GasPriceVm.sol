// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface GasPriceVm {
    function nextCallGasPrice(uint256 newGasPrice) external;
    function txGasPrice(uint256 newGasPrice) external;
    function assertEq(uint256 left, uint256 right) external pure;
}
