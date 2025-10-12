// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

contract GettersContract {
    // NOTE: calling the generated getter from the outside is much cheaper
    uint256 public number;

    function getNumber() public view returns (uint256) {
        // NOTE: always use the `state variable` directly this is the cheapest way
        return number;
    }

    function getNumberGetter() public view returns (uint256) {
        return this.number();
    }
}
