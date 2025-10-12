// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {SimpleStorage} from "./SimpleStorage.sol";

contract StorageFactory {
    address[] public tokenPairsCreate;
    mapping(address => mapping(address => address)) public tokenPairsCreated2;

    function createSimpleStorageContractCreate() external returns (address newCreatedContract) {
        bytes memory bytecode = type(SimpleStorage).creationCode;

        assembly {
            newCreatedContract := create(0, add(bytecode, 32), mload(bytecode))
        }

        SimpleStorage simpleStorage = SimpleStorage(newCreatedContract);
        tokenPairsCreate.push(address(simpleStorage));
    }

    function createSimpleStorageContractCreateNew() external returns (address newCreatedContract) {
        SimpleStorage createdContract = new SimpleStorage();
        newCreatedContract = address(createdContract);
        tokenPairsCreate.push(address(createdContract));
    }

    function createSimpleStorageContractCreate2(address tokenA, address tokenB)
        external
        returns (address newCreatedContract)
    {
        require(tokenA != tokenB, "StorageFactory: IDENTICAL_ADDRESSES");
        (address token0, address token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);
        require(token0 != address(0), "StorageFactory: INVALID_ADDRESS");
        require(tokenPairsCreated2[token0][token1] == address(0), "StorageFactory: PAIR_EXISTS");

        bytes memory bytecode = type(SimpleStorage).creationCode;

        bytes32 salt = keccak256(abi.encodePacked(token0, token1));

        assembly {
            newCreatedContract := create2(0, add(bytecode, 32), mload(bytecode), salt)
        }

        tokenPairsCreated2[token0][token1] = newCreatedContract;
        tokenPairsCreated2[token1][token0] = newCreatedContract;
    }

    function createSimpleStorageContractCreate2New(address tokenA, address tokenB)
        external
        returns (address newCreatedContract)
    {
        require(tokenA != tokenB, "StorageFactory: IDENTICAL_ADDRESSES");
        (address token0, address token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);
        require(token0 != address(0), "StorageFactory: INVALID_ADDRESS");
        require(tokenPairsCreated2[token0][token1] == address(0), "StorageFactory: PAIR_EXISTS");

        bytes32 salt = keccak256(abi.encodePacked(token0, token1));

        SimpleStorage createdContract = new SimpleStorage{salt: salt}();

        newCreatedContract = address(createdContract);

        tokenPairsCreated2[token0][token1] = newCreatedContract;
        tokenPairsCreated2[token1][token0] = newCreatedContract;
    }
}
