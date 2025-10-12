// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/payable/FundMe.sol";

contract FundFundMeInterations is Script {
    uint256 constant SEND_VALUE = 0.01 ether;

    function fundFundMe(address fundMeAddress) public {
        console2.log("fundFundMe: %s", msg.sender);

        vm.startBroadcast();
        FundMe(payable(fundMeAddress)).fund{value: SEND_VALUE}();
        vm.stopBroadcast();
    }

    function run() public {
        // address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment(
        //     "FundMe",
        //     block.chainid,
        // );
        // uint160 a = 1;
    }
}

contract WithdrawFundMeInterations is Script {
    function withdrawFundMe(address fundMeAddress) public {
        console2.log("withdrawFundMe: %s", msg.sender);

        vm.startBroadcast();
        FundMe(payable(fundMeAddress)).withdraw();
        vm.stopBroadcast();
    }

    function run() public {}
}
