// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

contract ExternalFunctions {
    uint256 public number;

    function doSomeTransformationToNumber() public view returns (uint256) {
        // transformations...
        return number;
    }

    // external (external): 24255
    // public   (external): 24255
    // external (public)  : 23443
    // public   (public)  : 23443
    function someTransactionFunction() public {
        // get number with transformations
        uint256 newNumber = doSomeTransformationToNumber();
        number = newNumber;
    }
}
