// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { IERC721Receiver } from "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";
import { IDeskfolk } from "./interfaces/IDeskfolk.sol";
import { IBeneficialOwnerRegistry } from "./interfaces/IBeneficialOwnerRegistry.sol";

contract DeskStakingVault is Ownable, ReentrancyGuard, IERC721Receiver {
    using SafeERC20 for IERC20;

    error NotDepositor();
    error AlreadyStaked();
    error CooldownNotStarted();
    error CooldownActive();
    error ZeroAmount();

    uint256 public constant WITHDRAWAL_COOLDOWN = 24 hours;
    uint256 private constant SCALE = 1e27;

    IERC20 public immutable desk;
    IDeskfolk public immutable nft;
    IBeneficialOwnerRegistry public immutable ownership;

    struct Stake {
        address depositor;
        uint40 withdrawalAvailableAt;
        uint256 rewardDebt;
    }

    mapping(uint256 => Stake) public stakes;
    uint256 public totalStaked;
    uint256 public rewardIndex;
    uint256 public undistributed;

    event Staked(uint256 indexed tokenId, address indexed depositor);
    event WithdrawalStarted(uint256 indexed tokenId, uint256 availableAt);
    event Withdrawn(uint256 indexed tokenId, address indexed depositor);
    event RewardNotified(uint256 amount);
    event RewardClaimed(uint256 indexed tokenId, address indexed depositor, uint256 amount);

    constructor(address desk_, address nft_, address ownership_, address owner_) Ownable(owner_) {
        desk = IERC20(desk_);
        nft = IDeskfolk(nft_);
        ownership = IBeneficialOwnerRegistry(ownership_);
    }

    function stake(uint256 tokenId) external nonReentrant {
        if (stakes[tokenId].depositor != address(0)) revert AlreadyStaked();
        nft.safeTransferFrom(msg.sender, address(this), tokenId);
        ownership.enterCustody(tokenId, msg.sender);
        stakes[tokenId] = Stake(msg.sender, 0, rewardIndex);
        totalStaked++;
        if (undistributed != 0) {
            rewardIndex += undistributed * SCALE / totalStaked;
            undistributed = 0;
        }
        emit Staked(tokenId, msg.sender);
    }

    function notifyReward(uint256 amount) external nonReentrant {
        if (amount == 0) revert ZeroAmount();
        desk.safeTransferFrom(msg.sender, address(this), amount);
        if (totalStaked == 0) undistributed += amount;
        else rewardIndex += amount * SCALE / totalStaked;
        emit RewardNotified(amount);
    }

    function claim(uint256 tokenId) public nonReentrant returns (uint256 amount) {
        Stake storage item = stakes[tokenId];
        if (item.depositor != msg.sender) revert NotDepositor();
        amount = (rewardIndex - item.rewardDebt) / SCALE;
        item.rewardDebt = rewardIndex;
        if (amount != 0) desk.safeTransfer(msg.sender, amount);
        emit RewardClaimed(tokenId, msg.sender, amount);
    }

    function startWithdrawal(uint256 tokenId) external {
        Stake storage item = stakes[tokenId];
        if (item.depositor != msg.sender) revert NotDepositor();
        item.withdrawalAvailableAt = uint40(block.timestamp + WITHDRAWAL_COOLDOWN);
        emit WithdrawalStarted(tokenId, item.withdrawalAvailableAt);
    }

    function withdraw(uint256 tokenId) external nonReentrant {
        Stake memory item = stakes[tokenId];
        if (item.depositor != msg.sender) revert NotDepositor();
        if (item.withdrawalAvailableAt == 0) revert CooldownNotStarted();
        if (block.timestamp < item.withdrawalAvailableAt) revert CooldownActive();
        uint256 amount = (rewardIndex - item.rewardDebt) / SCALE;
        delete stakes[tokenId];
        totalStaked--;
        ownership.exitCustody(tokenId);
        nft.safeTransferFrom(address(this), msg.sender, tokenId);
        if (amount != 0) desk.safeTransfer(msg.sender, amount);
        emit Withdrawn(tokenId, msg.sender);
    }

    function pending(uint256 tokenId) external view returns (uint256) {
        Stake memory item = stakes[tokenId];
        return item.depositor == address(0) ? 0 : (rewardIndex - item.rewardDebt) / SCALE;
    }

    function onERC721Received(address, address, uint256, bytes calldata)
        external
        pure
        returns (bytes4)
    {
        return IERC721Receiver.onERC721Received.selector;
    }
}
