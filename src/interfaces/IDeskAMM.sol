// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IDeskAMM {
    function sellNFT(uint256 tokenId, uint256 minOut) external;
}
