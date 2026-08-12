// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import "../Base.sol";
import { Properties } from "../Properties.sol";

/// @notice Handles the interaction with MandateRegistry
abstract contract MandateRegistryHandler is Properties {
    // ――――――――――――――――――――――――― Clamped ――――――――――――――――――――――――――

    function mandateRegistry_activate_clamped(uint256 tokenId, uint8 mandate) public {
        tokenId = inactiveOwnedToken(actor);
        if (tokenId == 0) return;
        mandate = uint8(mandate % 5);
        mandateRegistry_activate(tokenId, mandate);
    }

    function mandateRegistry_rebalance_clamped(uint256 tokenId, uint8 newMandate) public {
        tokenId = ownedToken(actor, true);
        if (tokenId == 0) return;
        (uint8 current,, bool active, bool suspended) = mandates.positions(tokenId);
        if (!active || suspended) return;
        newMandate = uint8(newMandate % 5);
        if (newMandate == current) newMandate = uint8((current + 1) % 5);
        skipTime(30 days);
        mandateRegistry_rebalance(tokenId, newMandate);
    }

    function mandateRegistry_claim_clamped(uint256 tokenId) public {
        tokenId = ownedToken(actor, true);
        if (tokenId == 0) return;
        mandateRegistry_claim(tokenId);
    }

    // ―――――――――――――――――――――――― Unclamped ―――――――――――――――――――――――――

    function mandateRegistry_activate(uint256 tokenId, uint8 mandate) public asActor {
        uint256 deskBefore = desk.balanceOf(actor);
        uint256 laneCountBefore = mandates.activeCount(mandate);
        uint256 accruingBefore = mandates.totalAccruing();
        mandates.activate(tokenId, mandate);
        ghosts.activationBurns += mandates.ACTIVATION_BURN();
        property_activationTransition(tokenId, mandate, deskBefore, laneCountBefore, accruingBefore);
    }

    function mandateRegistry_rebalance(uint256 tokenId, uint8 newMandate) public asActor {
        (uint8 oldLane,,,) = mandates.positions(tokenId);
        uint256 deskBefore = desk.balanceOf(actor);
        uint256 oldCountBefore = mandates.activeCount(oldLane);
        uint256 newCountBefore = mandates.activeCount(newMandate);
        uint256 accruingBefore = mandates.totalAccruing();
        uint256 oldAssetBefore = etfs[oldLane].balanceOf(actor);
        uint256 oldLaneOwed =
            rewards.pending(tokenId, oldLane) + rewards.claimableCredit(actor, oldLane);
        mandates.rebalance(tokenId, newMandate);
        ghosts.rebalanceBurns += mandates.REBALANCE_BURN();
        property_rebalanceTransition(
            tokenId,
            oldLane,
            newMandate,
            deskBefore,
            oldCountBefore,
            newCountBefore,
            accruingBefore,
            oldAssetBefore,
            oldLaneOwed
        );
    }

    function mandateRegistry_claim(uint256 tokenId) public asActor {
        (uint8 lane,,,) = mandates.positions(tokenId);
        uint256 assetBefore = etfs[lane].balanceOf(actor);
        uint256 amountOwed = rewards.pending(tokenId, lane) + rewards.claimableCredit(actor, lane);
        mandates.claim(tokenId);
        uint256 assetAfterFirst = etfs[lane].balanceOf(actor);
        mandates.claim(tokenId);
        uint256 assetAfterSecond = etfs[lane].balanceOf(actor);
        property_claimTransition(
            tokenId, lane, assetBefore, amountOwed, assetAfterFirst, assetAfterSecond
        );
    }
}
