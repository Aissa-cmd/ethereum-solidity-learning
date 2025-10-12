// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {ERC173} from "../interfaces/EIP173.sol";
// import {AggregatorV3Interface} from "./AggregatorV3Interface.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConverter.sol";

// import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

// Chain link ETH / USD Price Feed Address: 0x694AA1769357215DE4FAC081bf1f309aDC325306

// 1,035,944 (require)
// 949,896 (error)
// = 86,048

error NotOwner();
error OneEthRequired();
error SendFailed();

contract FundMe {
    using PriceConverter for uint256;

    event FallbackCalled(uint256 val);

    event ReceiveCalled(uint256 val);

    modifier onlyOnwer() {
        // require(msg.sender == owner, "FundMe: ONLY_OWNER");
        if (msg.sender != owner) {
            revert NotOwner();
        }
        _;
    }

    address public immutable owner;

    uint256 public constant minimumUsd = 5e18;
    AggregatorV3Interface private immutable priceFeed;

    address[] public funders;
    mapping(address funder => uint256 amountFunded) public addressToAmountFunded;

    constructor(address priceFeedAddress) {
        priceFeed = AggregatorV3Interface(priceFeedAddress);
        owner = msg.sender;
    }

    function fund() public payable {
        // require(
        //     msg.value.getConversionRate() >= minimumUsd,
        //     "FundMe: ONE_ETH_REQUIRED"
        // );
        if (msg.value.getConversionRate(priceFeed) < minimumUsd) {
            revert OneEthRequired();
        }

        funders.push(msg.sender);
        addressToAmountFunded[msg.sender] += msg.value;
    }

    function getPriceFeedVersion() external view returns (uint256) {
        return priceFeed.version();
    }

    function getLatestAnswer() external view returns (int256 answer) {
        (, answer,,,) = priceFeed.latestRoundData();
    }

    function withdraw() public onlyOnwer {
        (bool success,) = msg.sender.call{value: address(this).balance}("");
        if (!success) {
            revert SendFailed();
        }
        _cheaperReset();
    }

    // function withdrawTransfer() external onlyOnwer {
    //     payable(msg.sender).transfer(address(this).balance);
    //     _reset();
    // }

    // function withdrawSend() external onlyOnwer {
    //     bool success = payable(msg.sender).send(address(this).balance);
    //     // require(success, "FundMe: SEND_FAILED");
    //     if (!success) {
    //         revert SendFailed();
    //     }
    //     _reset();
    // }

    /* function WithdrawCall() public onlyOnwer {
        (bool success,) = msg.sender.call{value: address(this).balance}("");
        // require(success, "FundMe: SEND_FAILED");
        if (!success) {
            revert SendFailed();
        }
        _reset();
    }

    function WithdrawCallRevert() external onlyOnwer {
        (bool success,) = msg.sender.call{value: address(this).balance, gas: 2}("");
        // require(success, "FundMe: SEND_FAILED");
        if (!success) {
            revert SendFailed();
        }
        _reset();
    } */

    function _cheaperReset() internal {
        // NOTE: we store the array length in memroy, so the for loops reads the length
        // from memory (instead of storage) on every iteration to check the conditions
        // using the opcode `MLOAD` which is a lot cheaper
        uint256 fundersArrLenght = funders.length;
        for (uint256 funderIndex = 0; funderIndex < fundersArrLenght; funderIndex++) {
            addressToAmountFunded[funders[funderIndex]] = 0;
        }
        funders = new address[](0);
    }

    function _reset() internal {
        // NOTE: the for loop reads `funders.length` from storage on every iteration
        // to check the condition costing a lot of gas since it is using `SLOAD`
        // so we store the length in memory (check function _cheaperReset above)
        for (uint256 funderIndex = 0; funderIndex < funders.length; funderIndex++) {
            addressToAmountFunded[funders[funderIndex]] = 0;
        }
        funders = new address[](0);
    }

    receive() external payable {
        emit ReceiveCalled(4);
        fund();
    }

    fallback() external payable {
        emit FallbackCalled(6);
        fund();
    }
}
