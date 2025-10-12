// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {console2} from "forge-std/console2.sol";
import {Script} from "forge-std/Script.sol";
import {StorageFactory} from "../src/factory-contract/StorageFactory.sol";

contract StorageFactoryScript is Script {
    StorageFactory public storageFactory;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        storageFactory = new StorageFactory();

        console2.log("StorageFactory deployed at:", address(storageFactory));

        vm.stopBroadcast();
    }
}
