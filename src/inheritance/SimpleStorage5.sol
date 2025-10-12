// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {SimpleStorage} from "./SimpleStorage.sol";

contract SimpleStorage5 is SimpleStorage {
    function store(uint256 value) external override {
        favoriteNumbers[msg.sender] = value + 5;
    }
}
