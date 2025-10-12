// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

contract SafeMath {
    uint8 public number = 255;

    function inc() external {
        number += 1;
    }

    function incUnchecked() external {
        unchecked {
            number += 1;
        }
    }
}
