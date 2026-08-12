// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IBeneficialOwnerRegistry {
    function beneficialOwner(uint256 tokenId) external view returns (address);
    function custodianOf(uint256 tokenId) external view returns (address);
    function enterCustody(uint256 tokenId, address beneficiary) external;
    function exitCustody(uint256 tokenId) external;
}
