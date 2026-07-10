// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.34;

import {MyERC20TokenFactory} from "../contracts/MyERC20TokenFactory.sol";
import {MyERC20Token} from "../contracts/MyERC20Token.sol";
import {Test} from "forge-std/Test.sol";

contract MyERC20TokenFactoryTest is Test {
    MyERC20TokenFactory public factory;
    address public factoryAddr;

    address owner = makeAddr("owner");
    address acc0 = makeAddr("acc0");
    address acc1 = makeAddr("acc1");

    function setUp() public {
        vm.startPrank(owner);
        factory = new MyERC20TokenFactory();
        vm.stopPrank();

        factoryAddr = address(factory);
    }

    function test_CreateToken() public {
        MyERC20Token token = factory.create();

        assertNotEq(address(token), address(0));

        MyERC20Token[] memory tokens = factory.getAll();
        assertEq(tokens.length, 1);
        assertEq(address(tokens[0]), address(token));

        assertEq(token.name(), "kirillium");
        assertEq(token.symbol(), "KLD");
        assertEq(token.decimals(), 2);
        assertEq(token.totalSupply(), 1000);
        assertEq(token.isOwner(factoryAddr), true);
        assertEq(token.isOwner(owner), false);
    }

    function test_CreateMultipleTokens() public {
        MyERC20Token token0 = factory.create();
        MyERC20Token token1 = factory.create();
        MyERC20Token token2 = factory.create();

        assertNotEq(address(token0), address(0));
        assertNotEq(address(token1), address(0));
        assertNotEq(address(token2), address(0));

        MyERC20Token[] memory tokens = factory.getAll();
        assertEq(tokens.length, 3);

        assertEq(address(tokens[0]), address(token0));
        assertEq(address(tokens[1]), address(token1));
        assertEq(address(tokens[2]), address(token2));

        assertEq(tokens[0].totalSupply(), 1000);
        assertEq(tokens[1].totalSupply(), 1000);
        assertEq(tokens[2].totalSupply(), 1000);
    }
}