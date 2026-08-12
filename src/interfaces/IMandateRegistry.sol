// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IMandateRegistry {
    function isActive(uint256 tokenId) external view returns (bool);
    function mandateOf(uint256 tokenId) external view returns (uint8);
    function activeCount(uint256 lane) external view returns (uint256);
    function totalAccruing() external view returns (uint256);
    function suspendAccrual(uint256 tokenId) external;
    function resumeAccrual(uint256 tokenId) external;
    function settle(uint256 tokenId) external;
}
