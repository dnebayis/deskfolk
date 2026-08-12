// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { ERC721 } from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import { Address } from "@openzeppelin/contracts/utils/Address.sol";

interface IDeskfolkRenderer {
    function tokenURI(uint256 tokenId, uint256 seed) external view returns (string memory);
}

contract DeskfolkNFT is ERC721, Ownable, ReentrancyGuard {
    using Address for address payable;

    error SoldOut();
    error WalletCap();
    error InvalidQuantity();
    error RendererAlreadySet();
    error TokenDoesNotExist();
    error WrongMintPayment();
    error ZeroAddress();
    error SeedPending();

    uint256 public constant MAX_SUPPLY = 4_444;
    uint256 public constant WALLET_CAP = 2;
    uint256 public constant MINT_PRICE = 0.00055 ether;
    uint256 public totalSupply;
    IDeskfolkRenderer public renderer;
    address payable public immutable mintRecipient;

    mapping(address => uint256) public mintedBy;
    mapping(uint256 => uint256) private _seed;
    mapping(uint256 => uint64) public seedBlock;

    event RendererLocked(address indexed renderer);
    event SeedRequested(uint256 indexed tokenId, uint256 indexed blockNumber);
    event SeedFinalized(uint256 indexed tokenId, uint256 seed);

    constructor(address owner_, address payable mintRecipient_)
        ERC721("Deskfolk", "DESKFOLK")
        Ownable(owner_)
    {
        if (mintRecipient_ == address(0)) revert ZeroAddress();
        mintRecipient = mintRecipient_;
    }

    function mint(uint256 quantity) external payable nonReentrant {
        if (quantity == 0 || quantity > WALLET_CAP) revert InvalidQuantity();
        if (mintedBy[msg.sender] + quantity > WALLET_CAP) revert WalletCap();
        if (totalSupply + quantity > MAX_SUPPLY) revert SoldOut();
        if (msg.value != MINT_PRICE * quantity) revert WrongMintPayment();

        mintedBy[msg.sender] += quantity;
        for (uint256 i; i < quantity; ++i) {
            uint256 tokenId = ++totalSupply;
            uint64 revealAt = uint64(block.number + 1);
            seedBlock[tokenId] = revealAt;
            _mint(msg.sender, tokenId);
            emit SeedRequested(tokenId, revealAt);
        }
        mintRecipient.sendValue(msg.value);
    }

    /// @notice Finalization is permissionless and occurs after the paid mint is irreversible. A
    /// deterministic expiry fallback prevents a holder from suppressing an unfavorable reveal.
    function finalizeSeed(uint256 tokenId) public returns (uint256 seed) {
        if (_ownerOf(tokenId) == address(0)) revert TokenDoesNotExist();
        if (_seed[tokenId] != 0) return _seed[tokenId];
        uint256 revealAt = seedBlock[tokenId];
        if (block.number <= revealAt) revert SeedPending();
        bytes32 entropy = blockhash(revealAt);
        if (entropy == bytes32(0)) {
            entropy = keccak256(abi.encodePacked("DESKFOLK_EXPIRED_SEED", revealAt));
        }
        seed = uint256(keccak256(abi.encodePacked(entropy, tokenId, address(this))));
        if (seed == 0) seed = 1;
        _seed[tokenId] = seed;
        emit SeedFinalized(tokenId, seed);
    }

    function setRenderer(address renderer_) external onlyOwner {
        if (address(renderer) != address(0)) revert RendererAlreadySet();
        if (renderer_ == address(0)) revert InvalidQuantity();
        renderer = IDeskfolkRenderer(renderer_);
        emit RendererLocked(renderer_);
    }

    function seedOf(uint256 tokenId) external view returns (uint256) {
        if (_ownerOf(tokenId) == address(0)) revert TokenDoesNotExist();
        if (_seed[tokenId] == 0) revert SeedPending();
        return _seed[tokenId];
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        if (_ownerOf(tokenId) == address(0)) revert TokenDoesNotExist();
        if (_seed[tokenId] == 0) revert SeedPending();
        return renderer.tokenURI(tokenId, _seed[tokenId]);
    }
}
