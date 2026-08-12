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

    function deskAMM_requestRandomNFT_clamped(bytes32 commitment, uint256 maxIn) public {
        if (amm.inventoryLength() <= amm.outstandingRandomRequests()) return;
        maxIn = amm.BASE_PRICE() + amm.RANDOM_BUY_FEE();
        deskAMM_requestRandomNFT(commitment, maxIn);
    }

    function deskAMM_finalizeRandomNFT_clamped(address buyer) public {
        buyer = toActor(buyer);
        (uint64 selectionBlock,,) = amm.randomRequests(buyer);
        if (selectionBlock == 0) return;
        skipBlocks(2);
        deskAMM_finalizeRandomNFT(buyer);
    }

    function deskAMM_buySpecificNFT_clamped(uint256 tokenId, uint256 maxIn) public {
        uint256 length = amm.inventoryLength();
        if (length <= amm.outstandingRandomRequests()) return;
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

    function deskAMM_requestRandomNFT(bytes32 commitment, uint256 maxIn) public asActor {
        uint256 actorDeskBefore = desk.balanceOf(actor);
        uint256 ammDeskBefore = desk.balanceOf(address(amm));
        uint256 inventoryBefore = amm.inventoryLength();
        uint256 outstandingBefore = amm.outstandingRandomRequests();
        amm.requestRandomNFT(commitment, maxIn);
        property_randomRequestTransition(
            commitment, actorDeskBefore, ammDeskBefore, inventoryBefore, outstandingBefore
        );
    }

    function deskAMM_finalizeRandomNFT(address buyer) public asActor {
        uint256 inventoryBefore = amm.inventoryLength();
        uint256 outstandingBefore = amm.outstandingRandomRequests();
        uint256 finalizerDeskBefore = desk.balanceOf(actor);
        uint256 stakingDeskBefore = desk.balanceOf(address(staking));
        uint256 creatorDeskBefore = desk.balanceOf(amm.creator());
        (uint64 selectionBlock, bytes32 commitment,) = amm.randomRequests(buyer);
        uint256 selectedIndex = uint256(
            keccak256(abi.encodePacked(blockhash(selectionBlock), commitment, buyer))
        ) % inventoryBefore;
        uint256 expectedTokenId = amm.inventoryAt(selectedIndex);
        (uint8 lane,,,) = mandates.positions(expectedTokenId);
        uint256 laneCountBefore = mandates.activeCount(lane);
        uint256 accruingBefore = mandates.totalAccruing();
        uint256 tokenId = amm.finalizeRandomNFT(buyer);
        eq(tokenId, expectedTokenId, "SP-07: wrong committed selection");
        property_randomFinalizeTransition(
            buyer,
            tokenId,
            inventoryBefore,
            outstandingBefore,
            finalizerDeskBefore,
            stakingDeskBefore,
            creatorDeskBefore,
            lane,
            laneCountBefore,
            accruingBefore
        );
    }

    function deskAMM_buySpecificNFT(uint256 tokenId, uint256 maxIn) public asActor {
        uint256 inventoryBefore = amm.inventoryLength();
        uint256 outstandingBefore = amm.outstandingRandomRequests();
        uint256 actorDeskBefore = desk.balanceOf(actor);
        (uint8 lane,,,) = mandates.positions(tokenId);
        uint256 laneCountBefore = mandates.activeCount(lane);
        uint256 accruingBefore = mandates.totalAccruing();
        amm.buySpecificNFT(tokenId, maxIn);
        property_specificBuyTransition(
            tokenId,
            inventoryBefore,
            outstandingBefore,
            actorDeskBefore,
            lane,
            laneCountBefore,
            accruingBefore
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
