// SPDX-License-Identifier: GPL-3.0

pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {stdError} from "forge-std/StdError.sol";

contract TypesTest is Test {
    function test_EqUncheckedOverview() public pure {
        unchecked {
            int256 x = type(int256).min;
            assertEq(-x, x);
        }
    }

    function test_EqExponent0to0() public pure {
        uint256 a = 0 ** 0;
        uint256 b = 1;
        assertEq(a, b);
    }

    function test_Uint160ToAddress() public pure {
        address expected = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
        uint160 value = 1390849295786071768276380950238675083608645509734;
        assertEq(expected, address(value));
    }

    // function test_Bytes20ToAddress() public pure {
    //     address expected = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
    //     bytes20 value = bytes20(uint160(expected));
    //     assertEq(expected, value);
    // }

    /* function test_EqUCheckedOverview() public {
        int256 x = type(int256).min;
        
        int256 negativeX = helperNegative();
        vm.expectRevert();
        assertEq(x, negativeX);
    }

    function helperNegative() private pure returns (int256) {
        int256 x = type(int256).min;
        return -x;
    } */
}
