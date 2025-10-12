// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

contract SimpleStorage {
    uint256 public favoriteNumber;

    function setFavoriteNumber(uint256 number) external {
        favoriteNumber = number;
    }
}
