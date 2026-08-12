// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { Pausable } from "@openzeppelin/contracts/utils/Pausable.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { IMandateRegistry } from "./interfaces/IMandateRegistry.sol";
import { ISwapAdapter } from "./interfaces/ISwapAdapter.sol";
import { ETFRewardVault } from "./ETFRewardVault.sol";

contract RevenueRouter is Ownable, Pausable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    error NotFeeSource();
    error AdapterNotAllowed();
    error NoActiveDeskfolk();
    error BelowThreshold();
    error TooSoon();
    error SlippageTooHigh();
    error StaleQuote();
    error InvalidBucket();
    error ZeroAddress();

    uint256 public constant BPS = 10_000;
    uint256 public constant MAX_SLIPPAGE_BPS = 200;
    uint256 public constant MIN_INTERVAL = 1 days;
    uint256 public constant MAX_QUOTE_AGE = 15 minutes;

    IERC20 public immutable quoteToken;
    IERC20 public immutable desk;
    IMandateRegistry public immutable mandates;
    ETFRewardVault public immutable rewardVault;
    address public immutable teamTreasury;
    address public immutable ammReserve;
    address public immutable loanReserve;
    address public immutable operationsReserve;
    uint256 public immutable minimumHarvest;

    mapping(address => bool) public feeSource;
    mapping(address => bool) public adapterAllowed;
    uint256 public pendingETFQuote;
    uint256 public ammBuybackQuote;
    uint256 public loanBuybackQuote;
    uint256[7] public lastExecution; // ETF batch 0, AMM 5, loan 6

    event RevenueRouted(
        uint256 amount, uint256 etf, uint256 team, uint256 amm, uint256 loan, uint256 operations
    );
    event AdapterSet(address indexed adapter, bool allowed);
    event FeeSourceSet(address indexed source, bool allowed);
    event Harvested(uint8 indexed lane, uint256 quoteIn, uint256 assetOut, uint256 recipients);
    event BuybackExecuted(uint8 indexed bucket, uint256 quoteIn, uint256 deskOut);

    constructor(
        address quoteToken_,
        address desk_,
        address mandates_,
        address rewardVault_,
        address teamTreasury_,
        address ammReserve_,
        address loanReserve_,
        address operationsReserve_,
        uint256 minimumHarvest_,
        address owner_
    ) Ownable(owner_) {
        if (
            teamTreasury_ == address(0) || ammReserve_ == address(0) || loanReserve_ == address(0)
                || operationsReserve_ == address(0)
        ) revert ZeroAddress();
        quoteToken = IERC20(quoteToken_);
        desk = IERC20(desk_);
        mandates = IMandateRegistry(mandates_);
        rewardVault = ETFRewardVault(rewardVault_);
        teamTreasury = teamTreasury_;
        ammReserve = ammReserve_;
        loanReserve = loanReserve_;
        operationsReserve = operationsReserve_;
        minimumHarvest = minimumHarvest_;
    }

    function setFeeSource(address source, bool allowed) external onlyOwner {
        feeSource[source] = allowed;
        emit FeeSourceSet(source, allowed);
    }

    function setAdapter(address adapter, bool allowed) external onlyOwner {
        adapterAllowed[adapter] = allowed;
        emit AdapterSet(adapter, allowed);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function route(uint256 amount) external nonReentrant {
        if (!feeSource[msg.sender]) revert NotFeeSource();
        quoteToken.safeTransferFrom(msg.sender, address(this), amount);
        uint256 etfAmount = amount * 60 / 100;
        uint256 teamAmount = amount * 25 / 100;
        uint256 ammAmount = amount * 7 / 100;
        uint256 loanAmount = amount * 3 / 100;
        uint256 operationsAmount = amount - etfAmount - teamAmount - ammAmount - loanAmount;

        // Revenue received while nobody is eligible can never be captured by a future holder.
        if (mandates.totalAccruing() == 0) {
            operationsAmount += etfAmount;
            etfAmount = 0;
        }

        quoteToken.safeTransfer(teamTreasury, teamAmount);
        quoteToken.safeTransfer(operationsReserve, operationsAmount);
        ammBuybackQuote += ammAmount;
        loanBuybackQuote += loanAmount;
        pendingETFQuote += etfAmount;
        emit RevenueRouted(amount, etfAmount, teamAmount, ammAmount, loanAmount, operationsAmount);
    }

    /// @notice Buys and assigns every ETF lane atomically. Reward eligibility is defined at this
    /// execution point, so automation timing cannot mix two different population snapshots.
    function harvestAll(address[5] calldata adapters, uint256[5] calldata minOuts)
        external
        whenNotPaused
        nonReentrant
        returns (uint256[5] memory outputs)
    {
        uint256 amount = pendingETFQuote;
        _validateExecution(0, amount);
        uint256 total = mandates.totalAccruing();
        if (total == 0) revert NoActiveDeskfolk();

        pendingETFQuote = 0;
        lastExecution[0] = block.timestamp;
        uint256 assigned;
        uint8 lastLane;
        uint256[5] memory counts;
        uint256[5] memory budgets;
        for (uint8 lane; lane < 5; ++lane) {
            counts[lane] = mandates.activeCount(lane);
            if (counts[lane] != 0) {
                budgets[lane] = amount * counts[lane] / total;
                assigned += budgets[lane];
                lastLane = lane;
            }
        }
        budgets[lastLane] += amount - assigned;

        for (uint8 lane; lane < 5; ++lane) {
            uint256 budget = budgets[lane];
            if (budget == 0) continue;
            address adapter = adapters[lane];
            if (!adapterAllowed[adapter]) revert AdapterNotAllowed();
            address asset = address(rewardVault.assets(lane));
            _validateSlippage(adapter, address(quoteToken), asset, budget, minOuts[lane]);
            quoteToken.forceApprove(adapter, budget);
            uint256 out = ISwapAdapter(adapter)
                .swap(address(quoteToken), asset, budget, minOuts[lane], address(this));
            IERC20(asset).forceApprove(address(rewardVault), out);
            rewardVault.notifyReward(lane, out, counts[lane]);
            outputs[lane] = out;
            emit Harvested(lane, budget, out, counts[lane]);
        }
    }

    function executeBuyback(uint8 bucket, address adapter, uint256 minOut)
        external
        whenNotPaused
        nonReentrant
        returns (uint256 out)
    {
        if (bucket != 5 && bucket != 6) revert InvalidBucket();
        if (!adapterAllowed[adapter]) revert AdapterNotAllowed();
        uint256 amount = bucket == 5 ? ammBuybackQuote : loanBuybackQuote;
        _validateExecution(bucket, amount);
        _validateSlippage(adapter, address(quoteToken), address(desk), amount, minOut);
        if (bucket == 5) ammBuybackQuote = 0;
        else loanBuybackQuote = 0;
        lastExecution[bucket] = block.timestamp;
        quoteToken.forceApprove(adapter, amount);
        address recipient = bucket == 5 ? ammReserve : loanReserve;
        out = ISwapAdapter(adapter)
            .swap(address(quoteToken), address(desk), amount, minOut, recipient);
        emit BuybackExecuted(bucket, amount, out);
    }

    function _validateExecution(uint8 bucket, uint256 amount) internal view {
        if (amount < minimumHarvest) revert BelowThreshold();
        if (block.timestamp < lastExecution[bucket] + MIN_INTERVAL) revert TooSoon();
    }

    function _validateSlippage(
        address adapter,
        address tokenIn,
        address tokenOut,
        uint256 amount,
        uint256 minOut
    ) internal view {
        (uint256 expected, uint256 updatedAt) =
            ISwapAdapter(adapter).quote(tokenIn, tokenOut, amount);
        if (updatedAt > block.timestamp || block.timestamp - updatedAt > MAX_QUOTE_AGE) {
            revert StaleQuote();
        }
        if (minOut * BPS < expected * (BPS - MAX_SLIPPAGE_BPS)) revert SlippageTooHigh();
    }
}
