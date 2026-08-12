// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { Pausable } from "@openzeppelin/contracts/utils/Pausable.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { IERC721Receiver } from "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";
import { IDeskfolk } from "./interfaces/IDeskfolk.sol";
import { IBeneficialOwnerRegistry } from "./interfaces/IBeneficialOwnerRegistry.sol";
import { IMandateRegistry } from "./interfaces/IMandateRegistry.sol";
import { IRewardSink } from "./interfaces/IRewardSink.sol";
import { IDeskAMM } from "./interfaces/IDeskAMM.sol";

contract DeskLoanVault is Ownable, Pausable, ReentrancyGuard, IERC721Receiver {
    using SafeERC20 for IERC20;

    error InactiveNFT();
    error InvalidDuration();
    error ExistingLoan();
    error NotBorrower();
    error NotLiquidatable();
    error InsufficientReserve();
    error ZeroAddress();

    uint256 public constant PRINCIPAL = 7_500 ether;
    uint256 public constant APR_BPS = 1_500;
    uint256 public constant ORIGINATION_FEE_BPS = 50;
    uint256 public constant LIQUIDATOR_INCENTIVE_BPS = 200;
    uint256 public constant GRACE_PERIOD = 3 days;
    uint256 public constant LIQUIDATION_PROCEEDS = 14_400 ether;
    uint256 private constant BPS = 10_000;

    IERC20 public immutable desk;
    IDeskfolk public immutable nft;
    IBeneficialOwnerRegistry public immutable ownership;
    IMandateRegistry public immutable mandates;
    IRewardSink public immutable staking;
    IDeskAMM public immutable amm;
    address public immutable creator;

    struct Loan {
        address borrower;
        uint40 startedAt;
        uint40 dueAt;
        uint32 duration;
    }

    mapping(uint256 => Loan) public loans;

    event Borrowed(
        uint256 indexed tokenId, address indexed borrower, uint256 netAmount, uint256 dueAt
    );
    event Repaid(uint256 indexed tokenId, address indexed borrower, uint256 interest);
    event Liquidated(
        uint256 indexed tokenId,
        address indexed borrower,
        address indexed liquidator,
        uint256 incentive
    );

    constructor(
        address desk_,
        address nft_,
        address ownership_,
        address mandates_,
        address staking_,
        address amm_,
        address creator_,
        address owner_
    ) Ownable(owner_) {
        if (creator_ == address(0)) revert ZeroAddress();
        desk = IERC20(desk_);
        nft = IDeskfolk(nft_);
        ownership = IBeneficialOwnerRegistry(ownership_);
        mandates = IMandateRegistry(mandates_);
        staking = IRewardSink(staking_);
        amm = IDeskAMM(amm_);
        creator = creator_;
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function borrow(uint256 tokenId, uint32 duration) external whenNotPaused nonReentrant {
        if (!mandates.isActive(tokenId)) revert InactiveNFT();
        if (duration != 7 days && duration != 14 days && duration != 30 days) {
            revert InvalidDuration();
        }
        if (loans[tokenId].borrower != address(0)) revert ExistingLoan();
        uint256 fee = PRINCIPAL * ORIGINATION_FEE_BPS / BPS;
        if (desk.balanceOf(address(this)) < PRINCIPAL) revert InsufficientReserve();

        nft.safeTransferFrom(msg.sender, address(this), tokenId);
        ownership.enterCustody(tokenId, msg.sender);
        loans[tokenId] =
            Loan(msg.sender, uint40(block.timestamp), uint40(block.timestamp + duration), duration);
        desk.safeTransfer(msg.sender, PRINCIPAL - fee);
        _distributeIncome(fee);
        emit Borrowed(tokenId, msg.sender, PRINCIPAL - fee, block.timestamp + duration);
    }

    function repay(uint256 tokenId) external nonReentrant {
        Loan memory loan = loans[tokenId];
        if (loan.borrower != msg.sender) revert NotBorrower();
        uint256 interest = interestDue(tokenId);
        desk.safeTransferFrom(msg.sender, address(this), PRINCIPAL + interest);
        delete loans[tokenId];
        ownership.exitCustody(tokenId);
        nft.safeTransferFrom(address(this), msg.sender, tokenId);
        _distributeIncome(interest);
        emit Repaid(tokenId, msg.sender, interest);
    }

    function liquidate(uint256 tokenId) external whenNotPaused nonReentrant {
        Loan memory loan = loans[tokenId];
        if (loan.borrower == address(0) || block.timestamp <= uint256(loan.dueAt) + GRACE_PERIOD) {
            revert NotLiquidatable();
        }
        uint256 incentive = PRINCIPAL * LIQUIDATOR_INCENTIVE_BPS / BPS;
        mandates.settle(tokenId);
        delete loans[tokenId];
        ownership.exitCustody(tokenId);
        nft.approve(address(amm), tokenId);
        amm.sellNFT(tokenId, LIQUIDATION_PROCEEDS);
        desk.safeTransfer(msg.sender, incentive);
        desk.safeTransfer(loan.borrower, LIQUIDATION_PROCEEDS - PRINCIPAL - incentive);
        emit Liquidated(tokenId, loan.borrower, msg.sender, incentive);
    }

    function interestDue(uint256 tokenId) public view returns (uint256) {
        Loan memory loan = loans[tokenId];
        if (loan.borrower == address(0)) return 0;
        return PRINCIPAL * APR_BPS * uint256(loan.duration) / (BPS * 365 days);
    }

    function _distributeIncome(uint256 amount) internal {
        uint256 stakerAmount = amount * 70 / 100;
        uint256 creatorAmount = amount * 10 / 100;
        desk.safeTransfer(creator, creatorAmount);
        desk.forceApprove(address(staking), stakerAmount);
        staking.notifyReward(stakerAmount);
        // The remaining 20% stays in the loan reserve.
    }

    function onERC721Received(address, address, uint256, bytes calldata)
        external
        pure
        returns (bytes4)
    {
        return IERC721Receiver.onERC721Received.selector;
    }
}
