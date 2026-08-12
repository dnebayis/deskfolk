// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import "../Base.sol";
import { Properties } from "../Properties.sol";

/// @notice Handles the interaction with DeskAMM
abstract contract DeskAMMHandler is Properties {
    // ――――――――――――――――――――――――― Clamped ――――――――――――――――――――――――――

    function deskAMM_sellNFT_clamped(uint256 tokenId, uint256 minOut) public {
        tokenId = ownedToken(actor, true);
        if (tokenId == 0) return;
        minOut = amm.BASE_PRICE() - amm.SELL_FEE();
        deskAMM_sellNFT(tokenId, minOut);
    }

    function deskAMM_buySpecificNFT_clamped(uint256 tokenId, uint256 maxIn) public {
        uint256 length = amm.inventoryLength();
        if (length == 0) return;
        tokenId = amm.inventoryAt(tokenId % length);
        maxIn = amm.BASE_PRICE() + amm.SPECIFIC_BUY_FEE();
        deskAMM_buySpecificNFT(tokenId, maxIn);
    }

    // ―――――――――――――――――――――――― Unclamped ―――――――――――――――――――――――――

    function deskAMM_sellNFT(uint256 tokenId, uint256 minOut) public asActor {
        (uint8 lane,,,) = mandates.positions(tokenId);
        uint256 inventoryBefore = amm.inventoryLength();
        uint256 actorDeskBefore = desk.balanceOf(actor);
        uint256 laneCountBefore = mandates.activeCount(lane);
        uint256 accruingBefore = mandates.totalAccruing();
        amm.sellNFT(tokenId, minOut);
        ghosts.seenAMMOpened = true;
        property_sellTransition(
            tokenId, lane, inventoryBefore, actorDeskBefore, laneCountBefore, accruingBefore
        );
    }

    function deskAMM_buySpecificNFT(uint256 tokenId, uint256 maxIn) public asActor {
        uint256 inventoryBefore = amm.inventoryLength();
        uint256 actorDeskBefore = desk.balanceOf(actor);
        (uint8 lane,,,) = mandates.positions(tokenId);
        uint256 laneCountBefore = mandates.activeCount(lane);
        uint256 accruingBefore = mandates.totalAccruing();
        amm.buySpecificNFT(tokenId, maxIn);
        property_specificBuyTransition(
            tokenId, inventoryBefore, actorDeskBefore, lane, laneCountBefore, accruingBefore
        );
    }

    /// @notice SP-17: Execute an AMM sell and specific-buy round trip without state pollution beyond fees.
    function amm_sellSpecificBuyRoundTrip() public asActor {
        uint256 tokenId = ownedToken(actor, true);
        if (tokenId == 0) return;
        uint256 actorDeskBefore = desk.balanceOf(actor);
        PositionState memory positionBefore = _positionState(tokenId);
        amm.sellNFT(tokenId, amm.BASE_PRICE() - amm.SELL_FEE());
        ghosts.seenAMMOpened = true;
        amm.buySpecificNFT(tokenId, amm.BASE_PRICE() + amm.SPECIFIC_BUY_FEE());
        property_ammRoundTripNoProfit(tokenId, actorDeskBefore, positionBefore);
    }
}
