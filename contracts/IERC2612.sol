// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.34;

import "./IERC6093.sol";

interface IERC2612 is IERC6093 {
    function permit(address owner, address spender, uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s) external;
    function DOMAIN_SEPARATOR() external view returns (bytes32);
    function nonces(address owner) external view returns (uint256);
}
