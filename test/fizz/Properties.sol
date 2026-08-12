// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import { Snapshots } from "./Snapshots.sol";
import { PropertiesAsserts } from "./utils/PropertiesAsserts.sol";

/// @notice Contains the functions that check the properties (invariants)
abstract contract Properties is PropertiesAsserts, Snapshots {
    // ―――――――――――――――――――― Global properties ―――――――――――――――――――――
    // These properties must always hold after any function call.
    // They MUST BE PUBLIC so that fuzzers can find and call them.

    /// @notice GL-01: Live DESK supply plus fixed protocol burns equals initial supply.
    function property_deskSupplyConserved() public {
        eq(
            desk.totalSupply() + ghosts.activationBurns + ghosts.rebalanceBurns,
            desk.INITIAL_SUPPLY(),
            "GL-01: DESK supply and fixed burns do not reconcile"
        );
    }

    /// @notice GL-02: Tracked actor mint counters equal NFT total supply.
    function property_nftMintAccounting() public {
        uint256 minted;
        for (uint256 i; i < actors.length; ++i) {
            minted += nft.mintedBy(actors[i]);
        }
        eq(minted, nft.totalSupply(), "GL-02: actor mint counters do not equal NFT supply");
    }

    /// @notice GL-03: The NFT contract retains no native mint proceeds.
    function property_nftRetainsNoETH() public {
        eq(address(nft).balance, 0, "GL-03: NFT contract retained native currency");
    }

    /// @notice GL-04: Lane populations exactly match active, unsuspended positions.
    function property_lanePopulationConsistent() public {
        uint256[5] memory observed;
        uint256 accruing;
        uint256 supply = nft.totalSupply();
        for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
            (uint8 lane,, bool active, bool suspended) = mandates.positions(tokenId);
            if (suspended) t(active, "GL-04: suspended position is not active");
            if (active) {
                t(lane < 5, "GL-04: active position has invalid lane");
                if (!suspended) {
                    ++observed[lane];
                    ++accruing;
                }
            }
        }
        uint256 aggregate;
        for (uint8 lane; lane < 5; ++lane) {
            eq(observed[lane], mandates.activeCount(lane), "GL-04: lane count mismatch");
            aggregate += mandates.activeCount(lane);
        }
        eq(accruing, mandates.totalAccruing(), "GL-04: total accruing mismatch");
        eq(aggregate, mandates.totalAccruing(), "GL-04: lane aggregate mismatch");
    }

    /// @notice GL-05: Router quote balance covers every retained quote bucket.
    function property_routerQuoteSolvent() public {
        uint256 liabilities =
            router.pendingETFQuote() + router.ammBuybackQuote() + router.loanBuybackQuote();
        gte(
            quote.balanceOf(address(router)), liabilities, "GL-05: router quote undercollateralized"
        );
    }

    /// @notice GL-06: Each ETF vault balance covers pending rewards and tracked credits.
    function property_etfVaultSolvent() public {
        uint256 supply = nft.totalSupply();
        for (uint8 lane; lane < 5; ++lane) {
            uint256 liabilities;
            for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
                (uint8 tokenLane,, bool active, bool suspended) = mandates.positions(tokenId);
                if (active && !suspended && tokenLane == lane) {
                    liabilities += rewards.pending(tokenId, lane);
                }
            }
            for (uint256 i; i < actors.length; ++i) {
                liabilities += rewards.claimableCredit(actors[i], lane);
            }
            gte(
                etfs[lane].balanceOf(address(rewards)),
                liabilities,
                "GL-06: ETF vault does not cover fuzz-visible liabilities"
            );
        }
    }

    /// @notice GL-07: Stake records, stake count and DESK obligations reconcile.
    function property_stakingAccounting() public {
        uint256 liveStakes;
        uint256 obligations = staking.undistributed();
        uint256 supply = nft.totalSupply();
        for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
            (address depositor,, uint256 debt) = staking.stakes(tokenId);
            if (depositor != address(0)) {
                ++liveStakes;
                lte(debt, staking.rewardIndex(), "GL-07: stake debt exceeds reward index");
                obligations += staking.pending(tokenId);
            }
        }
        eq(liveStakes, staking.totalStaked(), "GL-07: totalStaked does not match records");
        gte(
            desk.balanceOf(address(staking)),
            obligations,
            "GL-07: staking DESK does not cover obligations"
        );
    }

    /// @notice GL-08: Physical custody, module records and beneficiaries remain synchronized.
    function property_custodySynchronized() public {
        uint256 supply = nft.totalSupply();
        uint256 inventoryLength = amm.inventoryLength();
        for (uint256 i; i < inventoryLength; ++i) {
            uint256 tokenId = amm.inventoryAt(i);
            t(tokenId != 0 && tokenId <= supply, "GL-08: invalid AMM inventory token");
            for (uint256 j = i + 1; j < inventoryLength; ++j) {
                neq(tokenId, amm.inventoryAt(j), "GL-08: duplicate AMM inventory token");
            }
            _assertCustodyToken(tokenId, address(amm));
            (,, bool active, bool suspended) = mandates.positions(tokenId);
            t(active && suspended, "GL-08: AMM inventory is not active and suspended");
        }
        for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
            address custodian = ownership.custodianOf(tokenId);
            (address depositor,,) = staking.stakes(tokenId);
            (address borrower,,,) = loans.loans(tokenId);
            bool inAMM = _isInAMMInventory(tokenId, inventoryLength);

            if (custodian == address(staking)) {
                t(depositor != address(0), "GL-08: staking custody lacks stake record");
                eq(
                    uint256(uint160(ownership.beneficialOwner(tokenId))),
                    uint256(uint160(depositor)),
                    "GL-08: wrong staking beneficiary"
                );
            } else {
                t(depositor == address(0), "GL-08: stake record lacks staking custody");
            }
            if (custodian == address(loans)) {
                t(borrower != address(0), "GL-08: loan custody lacks loan record");
                eq(
                    uint256(uint160(ownership.beneficialOwner(tokenId))),
                    uint256(uint160(borrower)),
                    "GL-08: wrong loan beneficiary"
                );
            } else {
                t(borrower == address(0), "GL-08: loan record lacks loan custody");
            }
            t((custodian == address(amm)) == inAMM, "GL-08: AMM custody and inventory disagree");
            if (custodian != address(0)) _assertCustodyToken(tokenId, custodian);
        }
    }

    /// @notice GL-09: Random requests, inventory backing and fixed payments reconcile.
    function property_randomRequestsBacked() public {
        uint256 liveRequests;
        for (uint256 i; i < actors.length; ++i) {
            (uint64 selectionBlock,, uint128 paid) = amm.randomRequests(actors[i]);
            if (selectionBlock != 0) {
                ++liveRequests;
                eq(
                    uint256(paid),
                    amm.BASE_PRICE() + amm.RANDOM_BUY_FEE(),
                    "GL-09: wrong escrowed random payment"
                );
            }
        }
        eq(liveRequests, amm.outstandingRandomRequests(), "GL-09: request count mismatch");
        lte(liveRequests, amm.inventoryLength(), "GL-09: requests exceed inventory");
    }

    /// @notice GL-10: Every active token reward debt is bounded by its lane index.
    function property_rewardDebtBounded() public {
        uint256 supply = nft.totalSupply();
        for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
            (uint8 lane,, bool active,) = mandates.positions(tokenId);
            if (active) {
                lte(
                    rewards.rewardDebt(tokenId),
                    rewards.rewardIndex(lane),
                    "GL-10: reward debt exceeds lane index"
                );
            }
        }
    }

    /// @notice GL-11: Once observed open, the AMM never closes.
    function property_marketOpeningMonotonic() public {
        t(!ghosts.seenAMMOpened || amm.isOpen(), "GL-11: observed-open AMM closed");
    }

    function _assertCustodyToken(uint256 tokenId, address custodian) internal {
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(custodian)),
            "GL-08: custodian lacks physical NFT"
        );
        t(ownership.beneficialOwner(tokenId) != address(0), "GL-08: zero custody beneficiary");
    }

    function _isInAMMInventory(uint256 tokenId, uint256 length) internal view returns (bool) {
        for (uint256 i; i < length; ++i) {
            if (amm.inventoryAt(i) == tokenId) return true;
        }
        return false;
    }

    // ――――――――――――――――――― Specific properties ――――――――――――――――――――
    // These properties must hold after specific function calls.
    // They MUST BE INTERNAL and called at the end of the relevant handlers.

    struct PositionState {
        uint8 lane;
        uint40 lastRebalance;
        bool active;
        bool suspended;
    }

    struct RouteState {
        uint256 actorQuote;
        uint256 adminQuote;
        uint256 routerQuote;
        uint256 pendingETF;
        uint256 ammBuyback;
        uint256 loanBuyback;
    }

    struct HarvestState {
        uint256 pendingETF;
        uint256 routerQuote;
        uint256[5] indexes;
        uint256[5] vaultBalances;
        uint256[5] counts;
    }

    /// @notice SP-01: Mint updates supply, ownership, seed scheduling, and ETH forwarding exactly.
    function property_mintTransition(
        uint256 supplyBefore,
        uint256 mintedBefore,
        uint256 recipientETHBefore,
        uint256 quantity,
        uint256 value
    ) internal {
        eq(nft.totalSupply(), supplyBefore + quantity, "SP-01: wrong NFT supply delta");
        eq(nft.mintedBy(actor), mintedBefore + quantity, "SP-01: wrong wallet mint delta");
        // In the harness `vm.prank(actor)` changes msg.sender, while the payable call's ETH is
        // supplied by FuzzTester. Therefore the immutable recipient always receives the full value,
        // including when that recipient is also the pranked actor.
        uint256 expectedRecipient = recipientETHBefore + value;
        eq(nft.mintRecipient().balance, expectedRecipient, "SP-01: mint proceeds not forwarded");
        for (uint256 tokenId = supplyBefore + 1; tokenId <= supplyBefore + quantity; ++tokenId) {
            eq(
                uint256(uint160(nft.ownerOf(tokenId))),
                uint256(uint160(actor)),
                "SP-01: wrong minted owner"
            );
            eq(nft.seedBlock(tokenId), block.number + 1, "SP-01: seed not scheduled for next block");
        }
    }

    /// @notice SP-02: Activation burns the fixed amount and initializes one accruing position.
    function property_activationTransition(
        uint256 tokenId,
        uint8 lane,
        uint256 deskBefore,
        uint256 laneCountBefore,
        uint256 accruingBefore
    ) internal {
        (uint8 actualLane,, bool active, bool suspended) = mandates.positions(tokenId);
        eq(
            desk.balanceOf(actor) + mandates.ACTIVATION_BURN(),
            deskBefore,
            "SP-02: wrong activation burn"
        );
        eq(actualLane, lane, "SP-02: wrong activation lane");
        t(active && !suspended, "SP-02: activated position has wrong state");
        eq(mandates.activeCount(lane), laneCountBefore + 1, "SP-02: lane count did not increase");
        eq(mandates.totalAccruing(), accruingBefore + 1, "SP-02: accruing count did not increase");
        eq(
            rewards.rewardDebt(tokenId),
            rewards.rewardIndex(lane),
            "SP-02: activation debt not initialized"
        );
    }

    /// @notice SP-03: Rebalance burns exactly, settles the old lane, and starts at destination index.
    function property_rebalanceTransition(
        uint256 tokenId,
        uint8 oldLane,
        uint8 newLane,
        uint256 deskBefore,
        uint256 oldCountBefore,
        uint256 newCountBefore,
        uint256 accruingBefore,
        uint256 oldAssetBefore,
        uint256 oldLaneOwed
    ) internal {
        (uint8 actualLane,, bool active, bool suspended) = mandates.positions(tokenId);
        eq(
            desk.balanceOf(actor) + mandates.REBALANCE_BURN(),
            deskBefore,
            "SP-03: wrong rebalance burn"
        );
        eq(actualLane, newLane, "SP-03: position did not move lanes");
        t(active && !suspended, "SP-03: rebalance changed active state");
        eq(mandates.activeCount(oldLane) + 1, oldCountBefore, "SP-03: old lane count wrong");
        eq(mandates.activeCount(newLane), newCountBefore + 1, "SP-03: new lane count wrong");
        eq(mandates.totalAccruing(), accruingBefore, "SP-03: rebalance changed accruing total");
        eq(
            etfs[oldLane].balanceOf(actor),
            oldAssetBefore + oldLaneOwed,
            "SP-03: old lane not settled"
        );
        eq(rewards.claimableCredit(actor, oldLane), 0, "SP-03: old lane credit not cleared");
        eq(
            rewards.rewardDebt(tokenId),
            rewards.rewardIndex(newLane),
            "SP-03: inherited destination rewards"
        );
    }

    /// @notice SP-04: Claim settles exactly once, clears credit, and synchronizes reward debt.
    function property_claimTransition(
        uint256 tokenId,
        uint8 lane,
        uint256 assetBefore,
        uint256 amountOwed,
        uint256 assetAfterFirst,
        uint256 assetAfterSecond
    ) internal {
        eq(assetAfterFirst, assetBefore + amountOwed, "SP-04: first claim paid wrong amount");
        eq(assetAfterSecond, assetAfterFirst, "SP-04: second claim paid twice");
        eq(rewards.rewardDebt(tokenId), rewards.rewardIndex(lane), "SP-04: debt not synchronized");
        eq(rewards.claimableCredit(actor, lane), 0, "SP-04: beneficiary credit not cleared");
    }

    /// @notice SP-05: AMM sell adds custody inventory, suspends accrual, and pays fixed net proceeds.
    function property_sellTransition(
        uint256 tokenId,
        uint8 lane,
        uint256 inventoryBefore,
        uint256 actorDeskBefore,
        uint256 laneCountBefore,
        uint256 accruingBefore
    ) internal {
        eq(amm.inventoryLength(), inventoryBefore + 1, "SP-05: inventory did not increase");
        t(
            _isInAMMInventory(tokenId, amm.inventoryLength()),
            "SP-05: sold NFT missing from inventory"
        );
        eq(
            desk.balanceOf(actor),
            actorDeskBefore + amm.BASE_PRICE() - amm.SELL_FEE(),
            "SP-05: wrong sell payout"
        );
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(address(amm))),
            "SP-05: AMM lacks NFT"
        );
        eq(
            uint256(uint160(ownership.custodianOf(tokenId))),
            uint256(uint160(address(amm))),
            "SP-05: custody not recorded"
        );
        eq(
            uint256(uint160(ownership.beneficialOwner(tokenId))),
            uint256(uint160(actor)),
            "SP-05: seller beneficiary lost"
        );
        (,, bool active, bool suspended) = mandates.positions(tokenId);
        t(active && suspended, "SP-05: sold NFT not active and suspended");
        eq(mandates.activeCount(lane) + 1, laneCountBefore, "SP-05: lane count not suspended");
        eq(mandates.totalAccruing() + 1, accruingBefore, "SP-05: accruing total not suspended");
    }

    /// @notice SP-06: Random request escrows the fixed payment and records a future-block commitment.
    function property_randomRequestTransition(
        bytes32 commitment,
        uint256 actorDeskBefore,
        uint256 ammDeskBefore,
        uint256 inventoryBefore,
        uint256 outstandingBefore
    ) internal {
        uint256 paid = amm.BASE_PRICE() + amm.RANDOM_BUY_FEE();
        (uint64 selectionBlock, bytes32 actualCommitment, uint128 recordedPaid) =
            amm.randomRequests(actor);
        eq(desk.balanceOf(actor) + paid, actorDeskBefore, "SP-06: wrong request payment");
        eq(desk.balanceOf(address(amm)), ammDeskBefore + paid, "SP-06: payment not escrowed");
        eq(amm.inventoryLength(), inventoryBefore, "SP-06: request changed inventory");
        eq(amm.outstandingRandomRequests(), outstandingBefore + 1, "SP-06: request count wrong");
        eq(selectionBlock, block.number + 1, "SP-06: selection block not in future");
        eq(uint256(actualCommitment), uint256(commitment), "SP-06: commitment changed");
        eq(uint256(recordedPaid), paid, "SP-06: wrong recorded payment");
    }

    /// @notice SP-07: Random finalization delivers one NFT and distributes the gross fee exactly.
    function property_randomFinalizeTransition(
        address buyer,
        uint256 tokenId,
        uint256 inventoryBefore,
        uint256 outstandingBefore,
        uint256 finalizerDeskBefore,
        uint256 stakingDeskBefore,
        uint256 creatorDeskBefore,
        uint8 lane,
        uint256 laneCountBefore,
        uint256 accruingBefore
    ) internal {
        eq(amm.inventoryLength() + 1, inventoryBefore, "SP-07: inventory not consumed");
        eq(
            amm.outstandingRandomRequests() + 1,
            outstandingBefore,
            "SP-07: request count not consumed"
        );
        (uint64 selectionBlock,, uint128 paid) = amm.randomRequests(buyer);
        eq(selectionBlock, 0, "SP-07: request not deleted");
        eq(uint256(paid), 0, "SP-07: request payment not cleared");
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(buyer)),
            "SP-07: NFT not delivered to buyer"
        );
        eq(uint256(uint160(ownership.custodianOf(tokenId))), 0, "SP-07: custody not cleared");
        (,, bool active, bool suspended) = mandates.positions(tokenId);
        t(active && !suspended, "SP-07: finalized NFT did not resume");
        eq(mandates.activeCount(lane), laneCountBefore + 1, "SP-07: lane count not resumed");
        eq(mandates.totalAccruing(), accruingBefore + 1, "SP-07: accruing total not resumed");
        eq(
            desk.balanceOf(actor),
            finalizerDeskBefore + amm.FINALIZER_REWARD(),
            "SP-07: wrong finalizer reward"
        );
        eq(
            desk.balanceOf(address(staking)),
            stakingDeskBefore + amm.RANDOM_BUY_FEE() * 70 / 100,
            "SP-07: wrong staking fee"
        );
        eq(
            desk.balanceOf(amm.creator()),
            creatorDeskBefore + amm.RANDOM_BUY_FEE() * 10 / 100,
            "SP-07: wrong creator fee"
        );
    }

    /// @notice SP-08: Specific purchase consumes only surplus inventory and resumes the purchased NFT.
    function property_specificBuyTransition(
        uint256 tokenId,
        uint256 inventoryBefore,
        uint256 outstandingBefore,
        uint256 actorDeskBefore,
        uint8 lane,
        uint256 laneCountBefore,
        uint256 accruingBefore
    ) internal {
        gt(inventoryBefore, outstandingBefore, "SP-08: purchase consumed reserved inventory");
        eq(amm.inventoryLength() + 1, inventoryBefore, "SP-08: inventory delta wrong");
        eq(amm.outstandingRandomRequests(), outstandingBefore, "SP-08: random commitments changed");
        t(
            !_isInAMMInventory(tokenId, amm.inventoryLength()),
            "SP-08: purchased token remains in inventory"
        );
        eq(
            desk.balanceOf(actor) + amm.BASE_PRICE() + amm.SPECIFIC_BUY_FEE(),
            actorDeskBefore,
            "SP-08: wrong specific-buy payment"
        );
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(actor)),
            "SP-08: buyer did not receive NFT"
        );
        eq(uint256(uint160(ownership.custodianOf(tokenId))), 0, "SP-08: custody not cleared");
        (,, bool active, bool suspended) = mandates.positions(tokenId);
        t(active && !suspended, "SP-08: purchased NFT did not resume");
        eq(mandates.activeCount(lane), laneCountBefore + 1, "SP-08: lane count not resumed");
        eq(mandates.totalAccruing(), accruingBefore + 1, "SP-08: accruing total not resumed");
    }

    /// @notice SP-09: Staking creates exact custody while preserving mandate and beneficiary state.
    function property_stakeTransition(
        uint256 tokenId,
        uint256 totalBefore,
        uint256 indexBefore,
        PositionState memory positionBefore
    ) internal {
        (address depositor, uint40 availableAt, uint256 debt) = staking.stakes(tokenId);
        eq(uint256(uint160(depositor)), uint256(uint160(actor)), "SP-09: wrong stake depositor");
        eq(availableAt, 0, "SP-09: withdrawal unexpectedly started");
        eq(debt, indexBefore, "SP-09: stake debt not initialized at existing index");
        eq(staking.totalStaked(), totalBefore + 1, "SP-09: total staked delta wrong");
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(address(staking))),
            "SP-09: staking lacks NFT"
        );
        eq(
            uint256(uint160(ownership.beneficialOwner(tokenId))),
            uint256(uint160(actor)),
            "SP-09: beneficiary changed"
        );
        _assertPositionEquals(tokenId, positionBefore, "SP-09: staking changed mandate");
    }

    /// @notice SP-10: Withdrawal deletes stake custody, returns the NFT, and preserves mandate state.
    function property_withdrawTransition(
        uint256 tokenId,
        uint256 totalBefore,
        uint256 actorDeskBefore,
        uint256 pendingBefore,
        PositionState memory positionBefore
    ) internal {
        (address depositor, uint40 availableAt, uint256 debt) = staking.stakes(tokenId);
        eq(uint256(uint160(depositor)), 0, "SP-10: stake depositor not deleted");
        eq(availableAt, 0, "SP-10: withdrawal timestamp not deleted");
        eq(debt, 0, "SP-10: stake debt not deleted");
        eq(staking.totalStaked() + 1, totalBefore, "SP-10: total staked delta wrong");
        eq(desk.balanceOf(actor), actorDeskBefore + pendingBefore, "SP-10: wrong withdrawal reward");
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(actor)),
            "SP-10: NFT not returned"
        );
        eq(uint256(uint160(ownership.custodianOf(tokenId))), 0, "SP-10: custody not cleared");
        _assertPositionEquals(tokenId, positionBefore, "SP-10: withdrawal changed mandate");
    }

    /// @notice SP-11: Borrow records fixed terms, preserves beneficiary, and transfers net principal.
    function property_borrowTransition(
        uint256 tokenId,
        uint32 duration,
        uint256 actorDeskBefore,
        uint256 startedAt,
        PositionState memory positionBefore
    ) internal {
        (address borrower, uint40 loanStarted, uint40 dueAt, uint32 actualDuration) =
            loans.loans(tokenId);
        uint256 fee = loans.PRINCIPAL() * loans.ORIGINATION_FEE_BPS() / 10_000;
        eq(uint256(uint160(borrower)), uint256(uint160(actor)), "SP-11: wrong borrower");
        eq(loanStarted, startedAt, "SP-11: wrong loan start");
        eq(dueAt, startedAt + duration, "SP-11: wrong loan due date");
        eq(actualDuration, duration, "SP-11: wrong loan duration");
        t(
            duration == 7 days || duration == 14 days || duration == 30 days,
            "SP-11: illegal duration"
        );
        eq(
            desk.balanceOf(actor),
            actorDeskBefore + loans.PRINCIPAL() - fee,
            "SP-11: wrong net principal"
        );
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(address(loans))),
            "SP-11: loan vault lacks NFT"
        );
        eq(
            uint256(uint160(ownership.beneficialOwner(tokenId))),
            uint256(uint160(actor)),
            "SP-11: borrower beneficiary lost"
        );
        _assertPositionEquals(tokenId, positionBefore, "SP-11: borrow changed mandate");
    }

    /// @notice SP-12: Repayment charges principal plus quoted interest and restores unchanged collateral.
    function property_repayTransition(
        uint256 tokenId,
        uint256 actorDeskBefore,
        uint256 repayment,
        PositionState memory positionBefore
    ) internal {
        (address borrower, uint40 startedAt, uint40 dueAt, uint32 duration) = loans.loans(tokenId);
        eq(uint256(uint160(borrower)), 0, "SP-12: loan borrower not deleted");
        eq(startedAt, 0, "SP-12: loan start not deleted");
        eq(dueAt, 0, "SP-12: loan due date not deleted");
        eq(duration, 0, "SP-12: loan duration not deleted");
        eq(desk.balanceOf(actor) + repayment, actorDeskBefore, "SP-12: wrong repayment charge");
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(actor)),
            "SP-12: collateral not returned"
        );
        eq(uint256(uint160(ownership.custodianOf(tokenId))), 0, "SP-12: custody not cleared");
        _assertPositionEquals(tokenId, positionBefore, "SP-12: repayment changed mandate");
    }

    /// @notice SP-13: Liquidation moves collateral to AMM and decomposes proceeds exactly.
    function property_liquidationTransition(
        uint256 tokenId,
        address borrower,
        uint256 borrowerDeskBefore,
        uint256 liquidatorDeskBefore,
        uint256 loanDeskBefore,
        uint256 inventoryBefore
    ) internal {
        uint256 incentive = loans.PRINCIPAL() * loans.LIQUIDATOR_INCENTIVE_BPS() / 10_000;
        uint256 equity = loans.LIQUIDATION_PROCEEDS() - loans.PRINCIPAL() - incentive;
        (address currentBorrower,,,) = loans.loans(tokenId);
        eq(uint256(uint160(currentBorrower)), 0, "SP-13: loan not deleted");
        uint256 expectedBorrower = borrowerDeskBefore + equity + (borrower == actor ? incentive : 0);
        uint256 expectedLiquidator =
            liquidatorDeskBefore + incentive + (borrower == actor ? equity : 0);
        eq(desk.balanceOf(borrower), expectedBorrower, "SP-13: wrong borrower equity");
        eq(desk.balanceOf(actor), expectedLiquidator, "SP-13: wrong liquidator incentive");
        eq(
            desk.balanceOf(address(loans)),
            loanDeskBefore + loans.PRINCIPAL(),
            "SP-13: principal not retained"
        );
        eq(amm.inventoryLength(), inventoryBefore + 1, "SP-13: AMM inventory did not increase");
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(address(amm))),
            "SP-13: AMM lacks collateral"
        );
        (,, bool active, bool suspended) = mandates.positions(tokenId);
        t(active && suspended, "SP-13: liquidated collateral not suspended");
    }

    /// @notice SP-14: Revenue routing conserves the exact waterfall including zero-population reroute.
    function property_routeConservation(
        uint256 amount,
        bool hadAccruing,
        RouteState memory beforeState
    ) internal {
        uint256 etfAmount = hadAccruing ? amount * 60 / 100 : 0;
        uint256 teamAmount = amount * 25 / 100;
        uint256 ammAmount = amount * 7 / 100;
        uint256 loanAmount = amount * 3 / 100;
        uint256 operationsAmount = amount - teamAmount - ammAmount - loanAmount - etfAmount;
        eq(quote.balanceOf(actor) + amount, beforeState.actorQuote, "SP-14: fee source debit wrong");
        eq(
            quote.balanceOf(admin),
            beforeState.adminQuote + teamAmount + operationsAmount,
            "SP-14: direct waterfall transfers wrong"
        );
        eq(router.pendingETFQuote(), beforeState.pendingETF + etfAmount, "SP-14: ETF bucket wrong");
        eq(router.ammBuybackQuote(), beforeState.ammBuyback + ammAmount, "SP-14: AMM bucket wrong");
        eq(
            router.loanBuybackQuote(),
            beforeState.loanBuyback + loanAmount,
            "SP-14: loan bucket wrong"
        );
        eq(
            quote.balanceOf(address(router)),
            beforeState.routerQuote + etfAmount + ammAmount + loanAmount,
            "SP-14: router retained balance wrong"
        );
        eq(
            etfAmount + teamAmount + ammAmount + loanAmount + operationsAmount,
            amount,
            "SP-14: waterfall not conserved"
        );
    }

    /// @notice SP-15: Atomic harvest clears pending quote and advances exactly the funded lane indexes.
    function property_harvestTransition(HarvestState memory beforeState) internal {
        eq(router.pendingETFQuote(), 0, "SP-15: pending ETF quote not cleared");
        eq(
            quote.balanceOf(address(router)) + beforeState.pendingETF,
            beforeState.routerQuote,
            "SP-15: quote spend wrong"
        );
        uint256 assigned;
        uint8 lastLane;
        uint256 total;
        for (uint8 lane; lane < 5; ++lane) {
            eq(
                mandates.activeCount(lane),
                beforeState.counts[lane],
                "SP-15: population changed during harvest"
            );
            total += beforeState.counts[lane];
            if (beforeState.counts[lane] != 0) lastLane = lane;
        }
        for (uint8 lane; lane < 5; ++lane) {
            uint256 budget =
                total == 0 ? 0 : beforeState.pendingETF * beforeState.counts[lane] / total;
            if (beforeState.counts[lane] != 0) assigned += budget;
            if (lane == lastLane) budget += beforeState.pendingETF - assigned;
            uint256 received =
                etfs[lane].balanceOf(address(rewards)) - beforeState.vaultBalances[lane];
            eq(received, budget * 1e12, "SP-15: wrong funded lane output");
            uint256 expectedIndex = beforeState.indexes[lane];
            if (beforeState.counts[lane] != 0) {
                expectedIndex += received * 1e27 / beforeState.counts[lane];
            }
            eq(rewards.rewardIndex(lane), expectedIndex, "SP-15: lane index delta wrong");
        }
    }

    /// @notice SP-16: Stake-withdraw round trip without rewards cannot create DESK and returns custody.
    function property_stakeRoundTripNoProfit(
        uint256 tokenId,
        uint256 actorDeskBefore,
        PositionState memory positionBefore
    ) internal {
        eq(desk.balanceOf(actor), actorDeskBefore, "SP-16: custody round trip created DESK");
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(actor)),
            "SP-16: NFT not returned"
        );
        eq(uint256(uint160(ownership.custodianOf(tokenId))), 0, "SP-16: custody not cleared");
        _assertPositionEquals(tokenId, positionBefore, "SP-16: custody round trip changed mandate");
    }

    /// @notice SP-17: AMM sell-specific-buy round trip returns the NFT and loses exactly both fees.
    function property_ammRoundTripNoProfit(
        uint256 tokenId,
        uint256 actorDeskBefore,
        PositionState memory positionBefore
    ) internal {
        eq(
            desk.balanceOf(actor) + amm.SELL_FEE() + amm.SPECIFIC_BUY_FEE(),
            actorDeskBefore,
            "SP-17: AMM round trip fee delta wrong"
        );
        eq(
            uint256(uint160(nft.ownerOf(tokenId))),
            uint256(uint160(actor)),
            "SP-17: NFT not returned"
        );
        eq(uint256(uint160(ownership.custodianOf(tokenId))), 0, "SP-17: custody not cleared");
        _assertPositionEquals(tokenId, positionBefore, "SP-17: AMM round trip changed mandate");
    }

    function _positionState(uint256 tokenId) internal view returns (PositionState memory state) {
        (state.lane, state.lastRebalance, state.active, state.suspended) =
            mandates.positions(tokenId);
    }

    function _assertPositionEquals(
        uint256 tokenId,
        PositionState memory expected,
        string memory reason
    ) internal {
        (uint8 lane, uint40 lastRebalance, bool active, bool suspended) =
            mandates.positions(tokenId);
        t(
            lane == expected.lane && lastRebalance == expected.lastRebalance
                && active == expected.active && suspended == expected.suspended,
            reason
        );
    }
}
