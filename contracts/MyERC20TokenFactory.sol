// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.34;

import "./MyERC20Token.sol";

contract MyERC20TokenFactory {
    MyERC20Token[] public tokens; 

    function create() external returns (MyERC20Token) {
        MyERC20Token token = new MyERC20Token();
        tokens.push(token);
        return token;
    }

    function getAll() external view returns (MyERC20Token[] memory) {
        return tokens;
    }
}