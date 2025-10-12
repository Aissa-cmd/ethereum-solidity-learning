// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {StdStyle} from "forge-std/StdStyle.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    NetworkConfig public activeNetworkConfig;

    uint8 constant PRICE_FEED_DECIMALS = 8;
    int256 constant PRICE_FEED_INITIAL_ANSWER = 2000e18;

    struct NetworkConfig {
        address priceFeed; // ETH/USD Price feed address
    }

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else {
            activeNetworkConfig = getAnvilEthConfig();
        }
    }

    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306});
    }

    function getAnvilEthConfig() public returns (NetworkConfig memory) {
        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        }

        // deploy a new price feed mock
        // return config with price feed being the address of the mock contract
        vm.startBroadcast();
        MockV3Aggregator mockV3Aggregator = new MockV3Aggregator(PRICE_FEED_DECIMALS, PRICE_FEED_INITIAL_ANSWER);
        vm.stopBroadcast();

        console2.log(StdStyle.bold(StdStyle.red("Deployed mockV3Aggregator to:")));

        return NetworkConfig({priceFeed: address(mockV3Aggregator)});
    }

    function run() public {}
}
