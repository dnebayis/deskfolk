// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IDeskfolk {
    function ownerOf(uint256 tokenId) external view returns (address);
    function safeTransferFrom(address from, address to, uint256 tokenId) external;
    function transferFrom(address from, address to, uint256 tokenId) external;
    function approve(address to, uint256 tokenId) external;
    function seedOf(uint256 tokenId) external view returns (uint256);
}
