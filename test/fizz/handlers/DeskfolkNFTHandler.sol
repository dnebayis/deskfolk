// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import "../Base.sol";
import { Properties } from "../Properties.sol";

/// @notice Handles the interaction with DeskfolkNFT
abstract contract DeskfolkNFTHandler is Properties {
    // ――――――――――――――――――――――――― Clamped ――――――――――――――――――――――――――

    function deskfolkNFT_mint_clamped(uint256 quantity) public {
        uint256 remaining = 2 - nft.mintedBy(actor);
        if (remaining == 0 || nft.totalSupply() == nft.MAX_SUPPLY()) return;
        quantity = clampBetween(quantity, 1, remaining);
        deskfolkNFT_mint(quantity);
    }

    function deskfolkNFT_finalizeSeed_clamped(uint256 tokenId) public {
        uint256 supply = nft.totalSupply();
        if (supply == 0) return;
        tokenId = clampBetween(tokenId, 1, supply);
        skipBlocks(2);
        deskfolkNFT_finalizeSeed(tokenId);
    }

    function deskfolkNFT_transferFrom_clamped(address from, address to, uint256 tokenId) public {
        from = actor;
        to = toActorNotCurrent(to);
        tokenId = ownedToken(actor, false);
        if (tokenId == 0) return;
        deskfolkNFT_transferFrom(from, to, tokenId);
    }

    // ―――――――――――――――――――――――― Unclamped ―――――――――――――――――――――――――

    function deskfolkNFT_mint(uint256 quantity) public asActor {
        uint256 value = quantity <= 2 ? nft.MINT_PRICE() * quantity : 0;
        uint256 supplyBefore = nft.totalSupply();
        uint256 mintedBefore = nft.mintedBy(actor);
        uint256 recipientETHBefore = nft.mintRecipient().balance;
        nft.mint{ value: value }(quantity);
        property_mintTransition(supplyBefore, mintedBefore, recipientETHBefore, quantity, value);
    }

    function deskfolkNFT_finalizeSeed(uint256 tokenId) public asActor {
        nft.finalizeSeed(tokenId);
    }

    function deskfolkNFT_transferFrom(address from, address to, uint256 tokenId) public asActor {
        nft.transferFrom(from, to, tokenId);
    }
}
