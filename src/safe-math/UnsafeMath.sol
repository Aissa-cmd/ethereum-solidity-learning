// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.6.0;

contract UnsafeMath {
    uint8 public number = 255;

    function inc() external {
        number += 1;
    }
}
