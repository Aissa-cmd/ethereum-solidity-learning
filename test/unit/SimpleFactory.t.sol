// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Test, console2} from "forge-std/Test.sol";
import {StorageFactory} from "../../src/factory-contract/StorageFactory.sol";

contract StorageFactoryTest {
    StorageFactory factory;

    function setUp() public {
        factory = new StorageFactory();
    }

    function testCreateSimpleStorageContractCreate() public {}

    function testCreateSimpleStorageContractCreateNew() public {}

    function testCreateSimpleStorageContractCreate2() public {}

    function testCreateSimpleStorageContractCreate2New() public {}
}
