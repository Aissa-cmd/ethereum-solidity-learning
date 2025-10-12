// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {console2} from "forge-std/console2.sol";
import {StdStyle} from "forge-std/StdStyle.sol";
import {FundMe} from "../../src/payable/FundMe.sol";
import {FundMeScript} from "../../script/FundMe.s.sol";

/* // NOTE:
- we run tests with `forge test`
- we can run an individual file with `forge test <file-name>`
- minimum of 2v `-vv` to show logs when running test
*/

contract FundMeTest is Test {
    FundMeScript fundMeScript;
    FundMe fundMe;

    address USER = makeAddr("USER");
    uint256 constant INITIAL_BALANCE = 10 ether;
    uint256 constant FUND_AMOUNT = 3e18;
    uint256 constant GAS_PRICE = 1;

    // function setUpSuite() public {
    //     console2.log(StdStyle.bold(StdStyle.red("setUpSuite > deploying fundMeScript contract")));
    //     fundMeScript = new FundMeScript();
    // }

    function setUp() public {
        fundMeScript = new FundMeScript();
        // NOTE: this function run before every test function
        // console2.log("a");
        // console2.log(StdStyle.red("a"));
        console2.log(StdStyle.bold(StdStyle.blue("setUp > deploying FundMe contract")));
        console2.log(StdStyle.bold(StdStyle.blue(address(this))));
        // vm.prank(msg.sender);
        // fundMe = new FundMe();
        fundMe = fundMeScript.run();
        vm.deal(USER, INITIAL_BALANCE);
    }

    function testMinimumUSDIsFive() public view {
        uint256 minimumUsd = fundMe.minimumUsd();
        assertEqDecimal(minimumUsd, 5e18, 18);
    }

    function testOwnerIsMsgSender() external view {
        // assertEq(fundMe.owner(), msg.sender);
        // QUESTION: why when using script the owner is `msg.sender` and not the Script contract `address(fundMeScript)`
        assertEq(fundMe.owner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view {
        assertEq(fundMe.getPriceFeedVersion(), 4);
    }

    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testFundUpdatesDataStrcutures() public {
        vm.prank(USER);
        fundMe.fund{value: FUND_AMOUNT}();
        assertEq(fundMe.addressToAmountFunded(USER), FUND_AMOUNT);
    }

    function testAddsFunderToArrayOfFunders() public {
        vm.prank(USER);
        fundMe.fund{value: FUND_AMOUNT}();
        assertEq(fundMe.funders(0), USER);
    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: FUND_AMOUNT}();
        _;
    }

    function testOnlyOnwerCanWithdraw() public funded {
        vm.expectRevert();
        vm.prank(USER);
        fundMe.withdraw();
    }

    function testWithdrawWithASingleFunder() public funded {
        // Arrange
        uint256 startingOwnerBalance = fundMe.owner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.prank(fundMe.owner());
        fundMe.withdraw();

        // Assert
        assertEq(fundMe.owner().balance, startingOwnerBalance + startingFundMeBalance);
        assertEq(address(fundMe).balance, 0);
    }

    // withdraw (_reset)        => 394920
    // withdraw (_cheaperReset) => 393988 (932)
    function testWithdrawFromMultipleFunders() public funded {
        // Arrange
        uint256 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        for (uint256 i = 0; i < numberOfFunders; i++) {
            // NOTE: hoax is a combination of vm.deal and vm.prank
            hoax(address(startingFunderIndex), FUND_AMOUNT);
            fundMe.fund{value: FUND_AMOUNT}();
        }

        uint256 startingOnwerBalance = fundMe.owner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        // uint256 gasStart = gasleft();
        // console2.log("gasStart:", gasStart);
        // vm.txGasPrice(GAS_PRICE);
        vm.startPrank(fundMe.owner());
        fundMe.withdraw();
        vm.stopPrank();
        // uint256 gasEnd = gasleft();
        // console2.log("gasEnd:", gasEnd);
        // uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;

        // Assert
        uint256 endingOwnerBalance = fundMe.owner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;

        assertEq(endingOwnerBalance, startingOnwerBalance + startingFundMeBalance);
        assertEq(endingFundMeBalance, 0);
    }
}
