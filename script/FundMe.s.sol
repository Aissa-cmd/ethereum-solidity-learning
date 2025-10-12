// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {FundMe} from "../src/payable/FundMe.sol";

contract FundMeScript is Script {
    function run() public returns (FundMe fundMe) {
        console2.log("FundMeScript > run: %s", msg.sender);

        HelperConfig helperConfig = new HelperConfig();
        address priceFeed = helperConfig.activeNetworkConfig();

        vm.startBroadcast();

        fundMe = new FundMe(priceFeed);

        console2.log("FundMe contract deployed at: %s", address(fundMe));

        vm.stopBroadcast();
    }
}
