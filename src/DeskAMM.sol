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

contract DeskAMM is Ownable, Pausable, ReentrancyGuard, IERC721Receiver {
    using SafeERC20 for IERC20;

    error MarketClosed();
    error InactiveNFT();
    error EmptyInventory();
    error NotInInventory();
    error Slippage();
    error InsufficientReserve();
    error ZeroAddress();
    error ExistingRandomRequest();
    error NoRandomRequest();
    error RandomnessNotReady();
    error RandomnessExpired();
    error InventoryReserved();

    uint256 public constant BASE_PRICE = 15_000 ether;
    uint256 public constant OPENING_RESERVE = 1_500_000 ether;
    uint256 public constant SELL_FEE = 600 ether;
    uint256 public constant RANDOM_BUY_FEE = 600 ether;
    uint256 public constant SPECIFIC_BUY_FEE = 1_200 ether;
    uint256 public constant FINALIZER_REWARD = 10 ether;

    struct RandomRequest {
        uint64 selectionBlock;
        bytes32 commitment;
        uint128 paid;
    }

    IERC20 public immutable desk;
    IDeskfolk public immutable nft;
    IBeneficialOwnerRegistry public immutable ownership;
    IMandateRegistry public immutable mandates;
    IRewardSink public immutable staking;
    address public immutable creator;

    uint256[] private _inventory;
    mapping(uint256 => uint256) private _inventoryIndex;
    mapping(address => RandomRequest) public randomRequests;
    uint256 public outstandingRandomRequests;
    bool public opened;

    event MarketOpened(uint256 reserve);
    event NFTSold(uint256 indexed tokenId, address indexed seller, uint256 netAmount);
    event NFTBought(
        uint256 indexed tokenId, address indexed buyer, uint256 totalAmount, bool specific
    );
    event RandomBuyRequested(
        address indexed buyer, uint256 indexed selectionBlock, bytes32 commitment
    );

    constructor(
        address desk_,
        address nft_,
        address ownership_,
        address mandates_,
        address staking_,
        address creator_,
        address owner_
    ) Ownable(owner_) {
        if (creator_ == address(0)) revert ZeroAddress();
        desk = IERC20(desk_);
        nft = IDeskfolk(nft_);
        ownership = IBeneficialOwnerRegistry(ownership_);
        mandates = IMandateRegistry(mandates_);
        staking = IRewardSink(staking_);
        creator = creator_;
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function inventoryLength() external view returns (uint256) {
        return _inventory.length;
    }

    function inventoryAt(uint256 index) external view returns (uint256) {
        return _inventory[index];
    }

    function isOpen() public view returns (bool) {
        return opened;
    }

    function sellNFT(uint256 tokenId, uint256 minOut) external whenNotPaused nonReentrant {
        uint256 reserve = desk.balanceOf(address(this));
        if (!opened) {
            if (reserve < OPENING_RESERVE) revert MarketClosed();
            opened = true;
            emit MarketOpened(reserve);
        }
        if (!mandates.isActive(tokenId)) revert InactiveNFT();
        uint256 net = BASE_PRICE - SELL_FEE;
        if (reserve < net) revert InsufficientReserve();
        if (net < minOut) revert Slippage();
        nft.safeTransferFrom(msg.sender, address(this), tokenId);
        ownership.enterCustody(tokenId, msg.sender);
        mandates.suspendAccrual(tokenId);
        _addInventory(tokenId);
        desk.safeTransfer(msg.sender, net);
        _distributeFee(SELL_FEE);
        emit NFTSold(tokenId, msg.sender, net);
    }

    function requestRandomNFT(bytes32 commitment, uint256 maxIn)
        external
        whenNotPaused
        nonReentrant
    {
        if (randomRequests[msg.sender].selectionBlock != 0) {
            revert ExistingRandomRequest();
        }
        if (_inventory.length <= outstandingRandomRequests) revert InventoryReserved();
        uint256 total = BASE_PRICE + RANDOM_BUY_FEE;
        if (total > maxIn) revert Slippage();
        desk.safeTransferFrom(msg.sender, address(this), total);
        uint64 selectionBlock = uint64(block.number + 1);
        randomRequests[msg.sender] = RandomRequest(selectionBlock, commitment, uint128(total));
        ++outstandingRandomRequests;
        emit RandomBuyRequested(msg.sender, selectionBlock, commitment);
    }

    /// @notice Anyone can finalize, so the buyer cannot reject an unfavorable result after paying.
    function finalizeRandomNFT(address buyer)
        external
        whenNotPaused
        nonReentrant
        returns (uint256 tokenId)
    {
        RandomRequest memory request = randomRequests[buyer];
        if (request.selectionBlock == 0) revert NoRandomRequest();
        if (block.number <= request.selectionBlock) revert RandomnessNotReady();
        bytes32 entropy = blockhash(request.selectionBlock);
        if (entropy == bytes32(0)) revert RandomnessExpired();
        uint256 index = uint256(keccak256(abi.encodePacked(entropy, request.commitment, buyer)))
            % _inventory.length;
        tokenId = _inventory[index];
        delete randomRequests[buyer];
        --outstandingRandomRequests;
        _removeInventory(tokenId);
        mandates.resumeAccrual(tokenId);
        ownership.exitCustody(tokenId);
        // No receiver callback means selection cannot be observed and reverted mid-finalization.
        nft.transferFrom(address(this), buyer, tokenId);
        desk.safeTransfer(msg.sender, FINALIZER_REWARD);
        // The documented 70/10 staker/creator shares are calculated on the full market fee.
        // Permissionless-finalizer compensation is charged against the AMM's retained share.
        _distributeFee(RANDOM_BUY_FEE);
        emit NFTBought(tokenId, buyer, request.paid, false);
    }

    function buySpecificNFT(uint256 tokenId, uint256 maxIn) external whenNotPaused nonReentrant {
        if (_inventoryIndex[tokenId] == 0) revert NotInInventory();
        // Every paid random request must retain one fulfillable inventory slot. Specific buyers
        // may only consume inventory that is not already economically reserved for those requests.
        if (_inventory.length <= outstandingRandomRequests) revert InventoryReserved();
        uint256 total = BASE_PRICE + SPECIFIC_BUY_FEE;
        if (total > maxIn) revert Slippage();
        _buy(tokenId, total, SPECIFIC_BUY_FEE, true);
    }

    function _buy(uint256 tokenId, uint256 total, uint256 fee, bool specific) internal {
        desk.safeTransferFrom(msg.sender, address(this), total);
        _removeInventory(tokenId);
        mandates.resumeAccrual(tokenId);
        ownership.exitCustody(tokenId);
        nft.safeTransferFrom(address(this), msg.sender, tokenId);
        _distributeFee(fee);
        emit NFTBought(tokenId, msg.sender, total, specific);
    }

    function _distributeFee(uint256 fee) internal {
        uint256 stakerAmount = fee * 70 / 100;
        uint256 creatorAmount = fee * 10 / 100;
        desk.safeTransfer(creator, creatorAmount);
        desk.forceApprove(address(staking), stakerAmount);
        staking.notifyReward(stakerAmount);
        // The remaining 20% stays in this contract as AMM reserve.
    }

    function _addInventory(uint256 tokenId) internal {
        _inventory.push(tokenId);
        _inventoryIndex[tokenId] = _inventory.length;
    }

    function _removeInventory(uint256 tokenId) internal {
        uint256 indexPlusOne = _inventoryIndex[tokenId];
        if (indexPlusOne == 0) revert NotInInventory();
        uint256 index = indexPlusOne - 1;
        uint256 last = _inventory[_inventory.length - 1];
        _inventory[index] = last;
        _inventoryIndex[last] = index + 1;
        _inventory.pop();
        delete _inventoryIndex[tokenId];
    }

    function onERC721Received(address, address, uint256, bytes calldata)
        external
        pure
        returns (bytes4)
    {
        return IERC721Receiver.onERC721Received.selector;
    }
}
