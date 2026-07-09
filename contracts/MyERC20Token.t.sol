// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.34;

import {MyERC20Token} from "./MyERC20Token.sol";
import {Test} from "forge-std/Test.sol";

contract MyERC20TokenTest is Test {
    MyERC20Token public token;

    address owner = makeAddr("owner");
    address acc0 = makeAddr("acc0");
    address acc1 = makeAddr("acc1");
    address acc2 = makeAddr("acc2");
    address acc3 = makeAddr("acc3");

    function setUp() public {
        vm.startPrank(owner);
        token = new MyERC20Token();
        vm.stopPrank();
    }

    function test_Initialisation() public {
        assertEq(token.isOwner(owner), true);

        assertEq(token.name(), "kirillium");
        assertEq(token.symbol(), "KLD");
        assertEq(token.decimals(), 2);
        assertEq(token.totalSupply(), 1000);
    }

    function testTransfer() public {
        vm.startPrank(owner);
            token.transfer(acc0, 100);
            token.transfer(acc1, 200);
            token.transfer(acc2, 300);
        vm.stopPrank();

        assertEq(token.balanceOf(owner), 400);
        assertEq(token.balanceOf(acc0), 100);
        assertEq(token.balanceOf(acc1), 200);
        assertEq(token.balanceOf(acc2), 300);
    }

    function testAprove() public {
        vm.startPrank(owner);
            token.approve(acc0, 100);
            token.approve(acc1, 200);
            token.approve(acc2, 300);
        vm.stopPrank();

        assertEq(token.allowance(owner, acc0), 100);
        assertEq(token.allowance(owner, acc1), 200);
        assertEq(token.allowance(owner, acc2), 300);
    }

    function testTransferFrom() public {
        vm.startPrank(owner);
            token.approve(acc0, 100);
            token.approve(acc1, 200);
            token.approve(acc2, 300);
        vm.stopPrank();

        vm.startPrank(acc0);
            token.transferFrom(owner, acc3, 50);
        vm.stopPrank();

        vm.startPrank(acc1);
            token.transferFrom(owner, acc3, 100);
        vm.stopPrank();

        vm.startPrank(acc2);
            token.transferFrom(owner, acc3, 150);
        vm.stopPrank();

        assertEq(token.balanceOf(owner), 700);
        assertEq(token.balanceOf(acc3), 300);

        assertEq(token.allowance(owner, acc0), 50);
        assertEq(token.allowance(owner, acc1), 100);
        assertEq(token.allowance(owner, acc2), 150);
    }
}