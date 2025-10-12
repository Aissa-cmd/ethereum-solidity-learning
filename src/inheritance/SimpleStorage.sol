// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

contract SimpleStorage {
    mapping(address => uint256) public favoriteNumbers;

    function store(uint256 value) external virtual {
        favoriteNumbers[msg.sender] = value;
    }
}
