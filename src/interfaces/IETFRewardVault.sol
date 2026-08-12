// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IETFRewardVault {
    function activateToken(uint256 tokenId, uint8 lane) external;
    function moveToken(uint256 tokenId, uint8 oldLane, uint8 newLane, address recipient) external;
    function suspendToken(uint256 tokenId, uint8 lane, address recipient) external;
    function resumeToken(uint256 tokenId, uint8 lane) external;
    function settleToken(uint256 tokenId, uint8 lane, address recipient) external returns (uint256);
    function creditToken(uint256 tokenId, uint8 lane, address recipient) external returns (uint256);
}
