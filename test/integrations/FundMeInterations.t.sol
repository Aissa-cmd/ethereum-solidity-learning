// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {console2} from "forge-std/console2.sol";
import {FundMeScript} from "../../script/FundMe.s.sol";
import {FundFundMeInterations, WithdrawFundMeInterations} from "../../script/FundFundMeInterations.s.sol";
import {FundMe} from "../../src/payable/FundMe.sol";

contract FundMeInterationsTest is Test {
    FundMeScript fundMeScript;
    FundMe fundMe;

    address USER = makeAddr("USER");
    uint256 constant INITIAL_BALANCE = 10 ether;
    uint256 constant FUND_AMOUNT = 3e18;
    uint256 constant GAS_PRICE = 1;

    function setUp() public {
        fundMeScript = new FundMeScript();
        fundMe = fundMeScript.run();
        vm.deal(USER, INITIAL_BALANCE);
    }

    function testUserCanFundInteractions() public {
        console2.log("testUserCanFundInteractions (%s): %s, %s", address(this), msg.sender, fundMe.owner());

        FundFundMeInterations fundInterations = new FundFundMeInterations();
        fundInterations.fundFundMe(address(fundMe));

        WithdrawFundMeInterations withdrawInterations = new WithdrawFundMeInterations();
        withdrawInterations.withdrawFundMe(address(fundMe));

        assert(address(fundMe).balance == 0);
    }
}
