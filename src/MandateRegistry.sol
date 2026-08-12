// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { Pausable } from "@openzeppelin/contracts/utils/Pausable.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import { IBeneficialOwnerRegistry } from "./interfaces/IBeneficialOwnerRegistry.sol";
import { IETFRewardVault } from "./interfaces/IETFRewardVault.sol";

interface IERC20Burnable {
    function burnFrom(address account, uint256 amount) external;
}

contract MandateRegistry is Ownable, Pausable, ReentrancyGuard {
    error NotBeneficiary();
    error AlreadyActive();
    error NotActive();
    error InvalidMandate();
    error CooldownActive();
    error NotModule();
    error AlreadySuspended();
    error NotSuspended();
    error VaultAlreadySet();

    uint256 public constant ACTIVATION_BURN = 22_500 ether;
    uint256 public constant REBALANCE_BURN = 5_625 ether;
    uint256 public constant REBALANCE_COOLDOWN = 30 days;

    IERC20Burnable public immutable desk;
    IBeneficialOwnerRegistry public immutable ownership;
    IETFRewardVault public rewardVault;

    struct Position {
        uint8 mandate;
        uint40 lastRebalance;
        bool active;
        bool suspended;
    }

    mapping(uint256 => Position) public positions;
    uint256[5] public activeCount;
    uint256 public totalAccruing;
    mapping(address => bool) public isModule;

    event Activated(uint256 indexed tokenId, uint8 indexed mandate, address indexed beneficiary);
    event Rebalanced(uint256 indexed tokenId, uint8 indexed oldMandate, uint8 indexed newMandate);
    event AccrualSuspended(uint256 indexed tokenId, address indexed recipient);
    event AccrualResumed(uint256 indexed tokenId);
    event ModuleSet(address indexed module, bool allowed);

    constructor(address desk_, address ownership_, address owner_) Ownable(owner_) {
        desk = IERC20Burnable(desk_);
        ownership = IBeneficialOwnerRegistry(ownership_);
    }

    function setRewardVault(address vault) external onlyOwner {
        if (address(rewardVault) != address(0)) revert VaultAlreadySet();
        rewardVault = IETFRewardVault(vault);
    }

    function setModule(address module, bool allowed) external onlyOwner {
        isModule[module] = allowed;
        emit ModuleSet(module, allowed);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function activate(uint256 tokenId, uint8 mandate) external whenNotPaused nonReentrant {
        if (mandate >= 5) revert InvalidMandate();
        Position storage position = positions[tokenId];
        if (position.active) revert AlreadyActive();
        address beneficiary = ownership.beneficialOwner(tokenId);
        if (beneficiary != msg.sender) revert NotBeneficiary();

        desk.burnFrom(msg.sender, ACTIVATION_BURN);
        position.mandate = mandate;
        position.lastRebalance = uint40(block.timestamp);
        position.active = true;
        activeCount[mandate]++;
        totalAccruing++;
        rewardVault.activateToken(tokenId, mandate);
        emit Activated(tokenId, mandate, beneficiary);
    }

    function rebalance(uint256 tokenId, uint8 newMandate) external whenNotPaused nonReentrant {
        if (newMandate >= 5) revert InvalidMandate();
        Position storage position = positions[tokenId];
        if (!position.active) revert NotActive();
        if (position.suspended) revert AlreadySuspended();
        if (ownership.beneficialOwner(tokenId) != msg.sender) revert NotBeneficiary();
        if (block.timestamp < uint256(position.lastRebalance) + REBALANCE_COOLDOWN) {
            revert CooldownActive();
        }
        uint8 oldMandate = position.mandate;
        if (oldMandate == newMandate) revert InvalidMandate();

        desk.burnFrom(msg.sender, REBALANCE_BURN);
        rewardVault.moveToken(tokenId, oldMandate, newMandate, msg.sender);
        activeCount[oldMandate]--;
        activeCount[newMandate]++;
        position.mandate = newMandate;
        position.lastRebalance = uint40(block.timestamp);
        emit Rebalanced(tokenId, oldMandate, newMandate);
    }

    function claim(uint256 tokenId) external nonReentrant returns (uint256) {
        Position memory position = positions[tokenId];
        if (!position.active || position.suspended) revert NotActive();
        address beneficiary = ownership.beneficialOwner(tokenId);
        if (beneficiary != msg.sender) revert NotBeneficiary();
        return rewardVault.settleToken(tokenId, position.mandate, beneficiary);
    }

    function settle(uint256 tokenId) external nonReentrant {
        if (!isModule[msg.sender]) revert NotModule();
        if (ownership.custodianOf(tokenId) != msg.sender) revert NotModule();
        Position memory position = positions[tokenId];
        if (!position.active || position.suspended) revert NotActive();
        address recipient = ownership.beneficialOwner(tokenId);
        rewardVault.creditToken(tokenId, position.mandate, recipient);
    }

    function suspendAccrual(uint256 tokenId) external nonReentrant {
        if (!isModule[msg.sender]) revert NotModule();
        if (ownership.custodianOf(tokenId) != msg.sender) revert NotModule();
        Position storage position = positions[tokenId];
        if (!position.active) revert NotActive();
        if (position.suspended) revert AlreadySuspended();
        address recipient = ownership.beneficialOwner(tokenId);
        rewardVault.suspendToken(tokenId, position.mandate, recipient);
        position.suspended = true;
        activeCount[position.mandate]--;
        totalAccruing--;
        emit AccrualSuspended(tokenId, recipient);
    }

    function resumeAccrual(uint256 tokenId) external nonReentrant {
        if (!isModule[msg.sender]) revert NotModule();
        if (ownership.custodianOf(tokenId) != msg.sender) revert NotModule();
        Position storage position = positions[tokenId];
        if (!position.active) revert NotActive();
        if (!position.suspended) revert NotSuspended();
        position.suspended = false;
        activeCount[position.mandate]++;
        totalAccruing++;
        rewardVault.resumeToken(tokenId, position.mandate);
        emit AccrualResumed(tokenId);
    }

    function isActive(uint256 tokenId) external view returns (bool) {
        return positions[tokenId].active;
    }

    function mandateOf(uint256 tokenId) external view returns (uint8) {
        return positions[tokenId].mandate;
    }
}
