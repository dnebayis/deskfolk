// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import "../Base.sol";
import { Properties } from "../Properties.sol";

/// @notice Handles the interaction with DeskStakingVault
abstract contract DeskStakingVaultHandler is Properties {
    // ――――――――――――――――――――――――― Clamped ――――――――――――――――――――――――――

    function deskStakingVault_stake_clamped(uint256 tokenId) public {
        tokenId = ownedToken(actor, true);
        if (tokenId == 0) return;
        deskStakingVault_stake(tokenId);
    }

    function deskStakingVault_claim_clamped(uint256 tokenId) public {
        tokenId = stakedToken(actor);
        if (tokenId == 0) return;
        deskStakingVault_claim(tokenId);
    }

    function deskStakingVault_startWithdrawal_clamped(uint256 tokenId) public {
        tokenId = stakedToken(actor);
        if (tokenId == 0) return;
        deskStakingVault_startWithdrawal(tokenId);
    }

    function deskStakingVault_withdraw_clamped(uint256 tokenId) public {
        tokenId = stakedToken(actor);
        if (tokenId == 0) return;
        (, uint40 availableAt,) = staking.stakes(tokenId);
        if (availableAt == 0) deskStakingVault_startWithdrawal(tokenId);
        skipTime(24 hours);
        deskStakingVault_withdraw(tokenId);
    }

    function deskStakingVault_secondary(uint8 selector, uint256 arg0) public {
        selector = uint8(selector % 1);
        if (selector == 0) _deskStakingVault_notifyReward(arg0);
    }

    // ―――――――――――――――――――――――― Unclamped ―――――――――――――――――――――――――

    function deskStakingVault_stake(uint256 tokenId) public asActor {
        uint256 totalBefore = staking.totalStaked();
        uint256 indexBefore = staking.rewardIndex();
        PositionState memory positionBefore = _positionState(tokenId);
        staking.stake(tokenId);
        property_stakeTransition(tokenId, totalBefore, indexBefore, positionBefore);
    }

    function deskStakingVault_claim(uint256 tokenId) public asActor {
        staking.claim(tokenId);
    }

    function deskStakingVault_startWithdrawal(uint256 tokenId) public asActor {
        staking.startWithdrawal(tokenId);
    }

    function deskStakingVault_withdraw(uint256 tokenId) public asActor {
        uint256 totalBefore = staking.totalStaked();
        uint256 actorDeskBefore = desk.balanceOf(actor);
        uint256 pendingBefore = staking.pending(tokenId);
        PositionState memory positionBefore = _positionState(tokenId);
        staking.withdraw(tokenId);
        property_withdrawTransition(
            tokenId, totalBefore, actorDeskBefore, pendingBefore, positionBefore
        );
    }

    /// @notice SP-16: Execute a reward-free stake, cooldown, and withdrawal round trip.
    function staking_roundTripNoProfit() public asActor {
        if (staking.undistributed() != 0) return;
        uint256 tokenId = ownedToken(actor, true);
        if (tokenId == 0) return;
        uint256 actorDeskBefore = desk.balanceOf(actor);
        PositionState memory positionBefore = _positionState(tokenId);
        staking.stake(tokenId);
        staking.startWithdrawal(tokenId);
        skipTime(staking.WITHDRAWAL_COOLDOWN());
        staking.withdraw(tokenId);
        property_stakeRoundTripNoProfit(tokenId, actorDeskBefore, positionBefore);
    }

    function _deskStakingVault_notifyReward(uint256 amount) internal {
        uint256 balance = desk.balanceOf(actor);
        if (balance == 0) return;
        amount = clampBetween(amount, 1, balance);
        vm.prank(actor);
        staking.notifyReward(amount);
    }
}
