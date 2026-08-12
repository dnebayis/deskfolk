// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { IMandateRegistry } from "./interfaces/IMandateRegistry.sol";

contract ETFRewardVault is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    error NotRegistry();
    error RegistryAlreadySet();
    error InvalidLane();
    error NoActiveDeskfolk();
    error PopulationChanged();
    error ZeroAddress();

    uint256 private constant SCALE = 1e27;
    address public registry;
    IERC20[5] public assets;
    uint256[5] public rewardIndex;
    mapping(uint256 => uint256) public rewardDebt;
    mapping(address => mapping(uint8 => uint256)) public claimableCredit;

    event RegistryLocked(address indexed registry);
    event RewardAdded(uint8 indexed lane, uint256 amount, uint256 indexIncrease);
    event RewardSettled(
        uint256 indexed tokenId, uint8 indexed lane, address indexed recipient, uint256 amount
    );
    event RewardCredited(
        uint256 indexed tokenId, uint8 indexed lane, address indexed account, uint256 amount
    );

    constructor(address[5] memory assets_, address owner_) Ownable(owner_) {
        for (uint256 i; i < 5; ++i) {
            if (assets_[i] == address(0)) revert InvalidLane();
            assets[i] = IERC20(assets_[i]);
        }
    }

    modifier onlyRegistry() {
        if (msg.sender != registry) revert NotRegistry();
        _;
    }

    function setRegistry(address registry_) external onlyOwner {
        if (registry != address(0)) revert RegistryAlreadySet();
        if (registry_ == address(0)) revert ZeroAddress();
        registry = registry_;
        emit RegistryLocked(registry_);
    }

    function notifyReward(uint8 lane, uint256 amount, uint256 expectedCount) external nonReentrant {
        if (lane >= 5) revert InvalidLane();
        uint256 count = IMandateRegistry(registry).activeCount(lane);
        if (count == 0) revert NoActiveDeskfolk();
        if (count != expectedCount) revert PopulationChanged();
        uint256 beforeBalance = assets[lane].balanceOf(address(this));
        assets[lane].safeTransferFrom(msg.sender, address(this), amount);
        uint256 received = assets[lane].balanceOf(address(this)) - beforeBalance;
        uint256 increase = received * SCALE / count;
        rewardIndex[lane] += increase;
        emit RewardAdded(lane, received, increase);
    }

    function activateToken(uint256 tokenId, uint8 lane) external onlyRegistry {
        rewardDebt[tokenId] = rewardIndex[lane];
    }

    function moveToken(uint256 tokenId, uint8 oldLane, uint8 newLane, address recipient)
        external
        onlyRegistry
        nonReentrant
    {
        _settle(tokenId, oldLane, recipient);
        rewardDebt[tokenId] = rewardIndex[newLane];
    }

    function suspendToken(uint256 tokenId, uint8 lane, address recipient)
        external
        onlyRegistry
        nonReentrant
    {
        _settle(tokenId, lane, recipient);
    }

    function resumeToken(uint256 tokenId, uint8 lane) external onlyRegistry {
        rewardDebt[tokenId] = rewardIndex[lane];
    }

    function settleToken(uint256 tokenId, uint8 lane, address recipient)
        external
        onlyRegistry
        nonReentrant
        returns (uint256)
    {
        return _settle(tokenId, lane, recipient);
    }

    function creditToken(uint256 tokenId, uint8 lane, address recipient)
        external
        onlyRegistry
        returns (uint256)
    {
        return _credit(tokenId, lane, recipient);
    }

    /// @notice Deferred credits keep custody/liquidation live even if an ETF temporarily blocks
    /// transfers. The credited account may later choose a different recipient.
    function claimCredit(uint8 lane, address recipient)
        external
        nonReentrant
        returns (uint256 amount)
    {
        if (lane >= 5) revert InvalidLane();
        if (recipient == address(0)) revert ZeroAddress();
        amount = claimableCredit[msg.sender][lane];
        claimableCredit[msg.sender][lane] = 0;
        if (amount != 0) assets[lane].safeTransfer(recipient, amount);
    }

    function pending(uint256 tokenId, uint8 lane) external view returns (uint256) {
        uint256 index = rewardIndex[lane];
        uint256 debt = rewardDebt[tokenId];
        return index > debt ? (index - debt) / SCALE : 0;
    }

    function _settle(uint256 tokenId, uint8 lane, address recipient)
        internal
        returns (uint256 amount)
    {
        uint256 index = rewardIndex[lane];
        uint256 debt = rewardDebt[tokenId];
        rewardDebt[tokenId] = index;
        if (index > debt) amount = (index - debt) / SCALE;
        amount += claimableCredit[recipient][lane];
        claimableCredit[recipient][lane] = 0;
        if (amount != 0) assets[lane].safeTransfer(recipient, amount);
        emit RewardSettled(tokenId, lane, recipient, amount);
    }

    function _credit(uint256 tokenId, uint8 lane, address recipient)
        internal
        returns (uint256 amount)
    {
        uint256 index = rewardIndex[lane];
        uint256 debt = rewardDebt[tokenId];
        rewardDebt[tokenId] = index;
        if (index > debt) {
            amount = (index - debt) / SCALE;
            claimableCredit[recipient][lane] += amount;
        }
        emit RewardCredited(tokenId, lane, recipient, amount);
    }
}
