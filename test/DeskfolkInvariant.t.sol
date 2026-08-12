// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Test } from "forge-std/Test.sol";
import { StdInvariant } from "forge-std/StdInvariant.sol";
import { DESKToken } from "../src/DESKToken.sol";
import { DeskfolkNFT } from "../src/DeskfolkNFT.sol";
import { BeneficialOwnerRegistry } from "../src/BeneficialOwnerRegistry.sol";
import { MandateRegistry } from "../src/MandateRegistry.sol";
import { ETFRewardVault } from "../src/ETFRewardVault.sol";
import { MockERC20 } from "../src/mocks/MockERC20.sol";

contract MandateHandler is Test {
    DESKToken public immutable desk;
    DeskfolkNFT public immutable nft;
    MandateRegistry public immutable mandates;

    address[24] public actors;
    uint256[] public activatedTokens;
    uint256 public activationCount;
    uint256 public rebalanceCount;

    constructor(DESKToken desk_, DeskfolkNFT nft_, MandateRegistry mandates_) {
        desk = desk_;
        nft = nft_;
        mandates = mandates_;
    }

    function initializeActors() external {
        for (uint256 i; i < actors.length; ++i) {
            address actor = address(uint160(uint256(keccak256(abi.encode("deskfolk-actor", i)))));
            actors[i] = actor;
            vm.deal(actor, 1 ether);
            desk.transfer(actor, 100_000 ether);
            vm.prank(actor);
            desk.approve(address(mandates), type(uint256).max);
        }
    }

    function mintAndActivate(uint256 actorSeed, uint8 laneSeed) external {
        address actor = actors[bound(actorSeed, 0, actors.length - 1)];
        if (nft.mintedBy(actor) >= nft.WALLET_CAP()) return;

        vm.startPrank(actor);
        nft.mint{ value: nft.MINT_PRICE() }(1);
        uint256 tokenId = nft.totalSupply();
        mandates.activate(tokenId, uint8(bound(laneSeed, 0, 4)));
        vm.stopPrank();

        activatedTokens.push(tokenId);
        activationCount++;
    }

    function rebalance(uint256 tokenSeed, uint8 laneSeed, uint40 elapsedSeed) external {
        if (activatedTokens.length == 0) return;
        uint256 tokenId = activatedTokens[bound(tokenSeed, 0, activatedTokens.length - 1)];
        (uint8 oldLane, uint40 lastRebalance, bool active, bool suspended) =
            mandates.positions(tokenId);
        if (!active || suspended) return;

        uint8 newLane = uint8(bound(laneSeed, 0, 4));
        if (newLane == oldLane) newLane = (newLane + 1) % 5;
        uint256 elapsed = bound(elapsedSeed, 30 days, 180 days);
        vm.warp(uint256(lastRebalance) + elapsed);

        address actor = nft.ownerOf(tokenId);
        vm.prank(actor);
        mandates.rebalance(tokenId, newLane);
        rebalanceCount++;
    }

    function activatedTokenCount() external view returns (uint256) {
        return activatedTokens.length;
    }
}

contract DeskfolkInvariantTest is StdInvariant, Test {
    uint256 internal constant INITIAL_SUPPLY = 1_000_000_000 ether;

    DESKToken desk;
    DeskfolkNFT nft;
    MandateRegistry mandates;
    MandateHandler handler;

    function setUp() public {
        desk = new DESKToken(address(this));
        nft = new DeskfolkNFT(address(this), payable(address(0xBEEF)));
        BeneficialOwnerRegistry ownership = new BeneficialOwnerRegistry(address(nft), address(this));
        mandates = new MandateRegistry(address(desk), address(ownership), address(this));

        address[5] memory assets;
        for (uint256 i; i < assets.length; ++i) {
            assets[i] = address(new MockERC20("Mock ETF", "ETF", 18));
        }
        ETFRewardVault rewards = new ETFRewardVault(assets, address(this));
        rewards.setRegistry(address(mandates));
        mandates.setRewardVault(address(rewards));

        handler = new MandateHandler(desk, nft, mandates);
        desk.transfer(address(handler), 2_400_000 ether);
        handler.initializeActors();
        bytes4[] memory selectors = new bytes4[](2);
        selectors[0] = handler.mintAndActivate.selector;
        selectors[1] = handler.rebalance.selector;
        targetContract(address(handler));
        targetSelector(FuzzSelector({ addr: address(handler), selectors: selectors }));
    }

    function invariantBurnAccountingMatchesStateTransitions() public view {
        uint256 expectedBurn = handler.activationCount() * mandates.ACTIVATION_BURN()
            + handler.rebalanceCount() * mandates.REBALANCE_BURN();
        assertEq(desk.totalSupply(), INITIAL_SUPPLY - expectedBurn);
    }

    function invariantLanePopulationConservesActiveSupply() public view {
        uint256 laneTotal;
        for (uint256 i; i < 5; ++i) {
            laneTotal += mandates.activeCount(i);
        }
        assertEq(laneTotal, mandates.totalAccruing());
        assertEq(laneTotal, handler.activatedTokenCount());
    }

    function invariantMintAndWalletCapsHold() public view {
        assertLe(nft.totalSupply(), nft.MAX_SUPPLY());
        for (uint256 i; i < 24; ++i) {
            assertLe(nft.mintedBy(handler.actors(i)), nft.WALLET_CAP());
        }
    }
}
