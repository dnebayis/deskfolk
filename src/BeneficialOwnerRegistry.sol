// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { IDeskfolk } from "./interfaces/IDeskfolk.sol";

contract BeneficialOwnerRegistry is Ownable {
    error NotModule();
    error AlreadyInCustody();
    error WrongCustodian();
    error ZeroBeneficiary();
    error CustodyNotHeld();

    struct Custody {
        address module;
        address beneficiary;
    }

    IDeskfolk public immutable nft;
    mapping(address => bool) public isModule;
    mapping(uint256 => Custody) public custody;

    event ModuleSet(address indexed module, bool allowed);
    event CustodyEntered(
        uint256 indexed tokenId, address indexed module, address indexed beneficiary
    );
    event CustodyExited(uint256 indexed tokenId, address indexed module);

    constructor(address nft_, address owner_) Ownable(owner_) {
        nft = IDeskfolk(nft_);
    }

    function setModule(address module, bool allowed) external onlyOwner {
        isModule[module] = allowed;
        emit ModuleSet(module, allowed);
    }

    function beneficialOwner(uint256 tokenId) public view returns (address) {
        Custody memory item = custody[tokenId];
        return item.module == address(0) ? nft.ownerOf(tokenId) : item.beneficiary;
    }

    function custodianOf(uint256 tokenId) external view returns (address) {
        return custody[tokenId].module;
    }

    function enterCustody(uint256 tokenId, address beneficiary) external {
        if (!isModule[msg.sender]) revert NotModule();
        if (custody[tokenId].module != address(0)) revert AlreadyInCustody();
        if (beneficiary == address(0)) revert ZeroBeneficiary();
        if (nft.ownerOf(tokenId) != msg.sender) revert CustodyNotHeld();
        custody[tokenId] = Custody(msg.sender, beneficiary);
        emit CustodyEntered(tokenId, msg.sender, beneficiary);
    }

    function exitCustody(uint256 tokenId) external {
        if (custody[tokenId].module != msg.sender) revert WrongCustodian();
        delete custody[tokenId];
        emit CustodyExited(tokenId, msg.sender);
    }
}
