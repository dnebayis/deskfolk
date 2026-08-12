// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import "../Base.sol";
import { DeskfolkNFTHandler } from "./DeskfolkNFTHandler.sol";
import { MandateRegistryHandler } from "./MandateRegistryHandler.sol";
import { DeskAMMHandler } from "./DeskAMMHandler.sol";
import { DeskStakingVaultHandler } from "./DeskStakingVaultHandler.sol";
import { DeskLoanVaultHandler } from "./DeskLoanVaultHandler.sol";
import { RevenueRouterHandler } from "./RevenueRouterHandler.sol";

/// @notice Inherits from all the handlers to expose all entry points in a single contract.
///         Manages environment changes (e.g. current actor, current token, mocks setup, etc.).
abstract contract Handlers is
    DeskfolkNFTHandler,
    MandateRegistryHandler,
    DeskAMMHandler,
    DeskStakingVaultHandler,
    DeskLoanVaultHandler,
    RevenueRouterHandler
{
    function setCurrentActor(uint256 entropy) public {
        actor = actors[entropy % actors.length];
    }

    function lifecycleReward(uint8 lane, uint256 amount) public {
        uint256 tokenId = _ensureActive(lane);
        if (tokenId == 0) return;
        revenueRouter_route_clamped(amount);
        address[5] memory adapters;
        uint256[5] memory minOuts;
        revenueRouter_harvestAll_clamped(adapters, minOuts);
        mandateRegistry_claim_clamped(tokenId);
    }

    function lifecycleMarket(uint8 lane) public {
        uint256 tokenId = _ensureActive(lane);
        if (tokenId == 0) return;
        deskAMM_sellNFT_clamped(tokenId, 0);
        deskAMM_buySpecificNFT_clamped(tokenId, 0);
    }

    function lifecycleStake(uint8 lane, uint256 rewardAmount) public {
        uint256 tokenId = _ensureActive(lane);
        if (tokenId == 0) return;
        deskStakingVault_stake_clamped(tokenId);
        deskStakingVault_secondary(0, rewardAmount);
        deskStakingVault_claim_clamped(tokenId);
        deskStakingVault_withdraw_clamped(tokenId);
    }

    function lifecycleLiquidation(uint8 lane, uint32 duration) public {
        uint256 tokenId = _ensureActive(lane);
        if (tokenId == 0) return;
        uint8 claimLane = mandates.mandateOf(tokenId);
        deskLoanVault_borrow_clamped(tokenId, duration);
        skipTime(34 days);
        deskLoanVault_liquidate_clamped(tokenId);
        rewards.claimCredit(claimLane, actor);
    }

    function _ensureActive(uint8 lane) internal returns (uint256 tokenId) {
        tokenId = ownedToken(actor, true);
        if (tokenId != 0) return tokenId;
        tokenId = inactiveOwnedToken(actor);
        if (tokenId == 0 && nft.mintedBy(actor) < 2) {
            deskfolkNFT_mint_clamped(1);
            tokenId = inactiveOwnedToken(actor);
        }
        if (tokenId != 0) mandateRegistry_activate_clamped(tokenId, lane);
    }
}
