// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import "../Base.sol";
import { Properties } from "../Properties.sol";

/// @notice Handles the interaction with DeskLoanVault
abstract contract DeskLoanVaultHandler is Properties {
    // ――――――――――――――――――――――――― Clamped ――――――――――――――――――――――――――

    function deskLoanVault_borrow_clamped(uint256 tokenId, uint32 duration) public {
        tokenId = ownedToken(actor, true);
        if (tokenId == 0) return;
        uint32 selector = duration % 3;
        duration =
            selector == 0 ? uint32(7 days) : selector == 1 ? uint32(14 days) : uint32(30 days);
        deskLoanVault_borrow(tokenId, duration);
    }

    function deskLoanVault_repay_clamped(uint256 tokenId) public {
        tokenId = loanToken(actor);
        if (tokenId == 0) return;
        deskLoanVault_repay(tokenId);
    }

    function deskLoanVault_liquidate_clamped(uint256 tokenId) public {
        uint256 supply = nft.totalSupply();
        if (supply == 0) return;
        tokenId = clampBetween(tokenId, 1, supply);
        (address borrower,, uint40 dueAt,) = loans.loans(tokenId);
        if (borrower == address(0)) return;
        if (block.timestamp <= uint256(dueAt) + loans.GRACE_PERIOD()) skipTime(34 days);
        deskLoanVault_liquidate(tokenId);
    }

    // ―――――――――――――――――――――――― Unclamped ―――――――――――――――――――――――――

    function deskLoanVault_borrow(uint256 tokenId, uint32 duration) public asActor {
        uint256 actorDeskBefore = desk.balanceOf(actor);
        uint256 startedAt = block.timestamp;
        PositionState memory positionBefore = _positionState(tokenId);
        loans.borrow(tokenId, duration);
        property_borrowTransition(tokenId, duration, actorDeskBefore, startedAt, positionBefore);
    }

    function deskLoanVault_repay(uint256 tokenId) public asActor {
        uint256 actorDeskBefore = desk.balanceOf(actor);
        uint256 repayment = loans.PRINCIPAL() + loans.interestDue(tokenId);
        PositionState memory positionBefore = _positionState(tokenId);
        loans.repay(tokenId);
        property_repayTransition(tokenId, actorDeskBefore, repayment, positionBefore);
    }

    function deskLoanVault_liquidate(uint256 tokenId) public asActor {
        (address borrower,,,) = loans.loans(tokenId);
        uint256 borrowerDeskBefore = desk.balanceOf(borrower);
        uint256 liquidatorDeskBefore = desk.balanceOf(actor);
        uint256 loanDeskBefore = desk.balanceOf(address(loans));
        uint256 inventoryBefore = amm.inventoryLength();
        loans.liquidate(tokenId);
        ghosts.seenAMMOpened = true;
        property_liquidationTransition(
            tokenId,
            borrower,
            borrowerDeskBefore,
            liquidatorDeskBefore,
            loanDeskBefore,
            inventoryBefore
        );
    }
}
