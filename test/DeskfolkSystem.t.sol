// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Test } from "forge-std/Test.sol";
import { DESKToken } from "../src/DESKToken.sol";
import { DeskfolkNFT } from "../src/DeskfolkNFT.sol";
import { DeskfolkRenderer } from "../src/DeskfolkRenderer.sol";
import { BeneficialOwnerRegistry } from "../src/BeneficialOwnerRegistry.sol";
import { MandateRegistry } from "../src/MandateRegistry.sol";
import { ETFRewardVault } from "../src/ETFRewardVault.sol";
import { DeskStakingVault } from "../src/DeskStakingVault.sol";
import { DeskAMM } from "../src/DeskAMM.sol";
import { DeskLoanVault } from "../src/DeskLoanVault.sol";
import { MockERC20 } from "../src/mocks/MockERC20.sol";

contract DeskfolkSystemTest is Test {
    DESKToken desk;
    DeskfolkNFT nft;
    DeskfolkRenderer renderer;
    BeneficialOwnerRegistry ownership;
    MandateRegistry mandates;
    ETFRewardVault rewards;
    DeskStakingVault staking;
    DeskAMM amm;
    DeskLoanVault loans;
    MockERC20[5] assets;

    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address creator = makeAddr("creator");
    address liquidator = makeAddr("liquidator");

    function setUp() public {
        desk = new DESKToken(address(this));
        nft = new DeskfolkNFT(address(this), payable(creator));
        ownership = new BeneficialOwnerRegistry(address(nft), address(this));
        mandates = new MandateRegistry(address(desk), address(ownership), address(this));

        address[5] memory assetAddresses;
        string[5] memory symbols = ["SGOV", "SPY", "QQQ", "SOXX", "SLV"];
        for (uint256 i; i < 5; ++i) {
            assets[i] = new MockERC20(symbols[i], symbols[i], 18);
            assetAddresses[i] = address(assets[i]);
        }
        rewards = new ETFRewardVault(assetAddresses, address(this));
        rewards.setRegistry(address(mandates));
        mandates.setRewardVault(address(rewards));
        renderer = new DeskfolkRenderer(address(mandates));
        nft.setRenderer(address(renderer));

        staking =
            new DeskStakingVault(address(desk), address(nft), address(ownership), address(this));
        amm = new DeskAMM(
            address(desk),
            address(nft),
            address(ownership),
            address(mandates),
            address(staking),
            creator,
            address(this)
        );
        loans = new DeskLoanVault(
            address(desk),
            address(nft),
            address(ownership),
            address(mandates),
            address(staking),
            address(amm),
            creator,
            address(this)
        );

        ownership.setModule(address(staking), true);
        ownership.setModule(address(amm), true);
        ownership.setModule(address(loans), true);
        mandates.setModule(address(amm), true);
        mandates.setModule(address(loans), true);

        desk.transfer(alice, 100_000 ether);
        desk.transfer(bob, 100_000 ether);
        desk.transfer(creator, 20_000 ether);
        desk.transfer(address(amm), 1_500_000 ether);
        desk.transfer(address(loans), 100_000 ether);
    }

    function _mintAndActivate(address user, uint8 lane) internal returns (uint256 tokenId) {
        vm.deal(user, 1 ether);
        vm.startPrank(user);
        nft.mint{ value: nft.MINT_PRICE() }(1);
        tokenId = nft.totalSupply();
        desk.approve(address(mandates), type(uint256).max);
        mandates.activate(tokenId, lane);
        vm.stopPrank();
    }

    function _notify(uint8 lane, uint256 amount) internal {
        assets[lane].mint(address(this), amount);
        assets[lane].approve(address(rewards), amount);
        rewards.notifyReward(lane, amount, mandates.activeCount(lane));
    }

    function testTokenSupplyAndBurnCeiling() public view {
        assertEq(desk.totalSupply(), 1_000_000_000 ether);
        assertEq(nft.MAX_SUPPLY() * mandates.ACTIVATION_BURN(), 99_990_000 ether);
    }

    function testMintCapAndOnchainURI() public {
        uint256 mintPrice = nft.MINT_PRICE();
        vm.deal(alice, 1 ether);
        vm.startPrank(alice);
        nft.mint{ value: mintPrice * 2 }(2);
        vm.expectRevert(DeskfolkNFT.WalletCap.selector);
        nft.mint{ value: mintPrice }(1);
        vm.stopPrank();
        assertEq(nft.totalSupply(), 2);
        vm.expectRevert(DeskfolkNFT.SeedPending.selector);
        nft.tokenURI(1);
        vm.roll(block.number + 2);
        nft.finalizeSeed(1);
        assertTrue(bytes(nft.tokenURI(1)).length > 500);
    }

    function testMintPriceForwardsDirectlyAndRejectsWrongValue() public {
        uint256 mintPrice = nft.MINT_PRICE();
        vm.deal(alice, 1 ether);
        uint256 beforeBalance = creator.balance;
        vm.prank(alice);
        nft.mint{ value: mintPrice }(1);
        assertEq(creator.balance - beforeBalance, mintPrice);
        assertEq(address(nft).balance, 0);

        vm.prank(bob);
        vm.expectRevert(DeskfolkNFT.WrongMintPayment.selector);
        nft.mint(1);
    }

    function testActivationBurnsExactAndCannotRepeat() public {
        uint256 beforeSupply = desk.totalSupply();
        uint256 tokenId = _mintAndActivate(alice, 1);
        assertEq(beforeSupply - desk.totalSupply(), 22_500 ether);
        vm.prank(alice);
        vm.expectRevert(MandateRegistry.AlreadyActive.selector);
        mandates.activate(tokenId, 1);
    }

    function testRewardClaimAndTransferFollowCurrentBeneficiary() public {
        uint256 tokenId = _mintAndActivate(alice, 0);
        _notify(0, 100 ether);
        vm.prank(alice);
        mandates.claim(tokenId);
        assertEq(assets[0].balanceOf(alice), 100 ether);

        vm.prank(alice);
        nft.transferFrom(alice, bob, tokenId);
        _notify(0, 40 ether);
        vm.prank(bob);
        mandates.claim(tokenId);
        assertEq(assets[0].balanceOf(bob), 40 ether);
    }

    function testRebalanceSettlesOldAndCannotCaptureDestinationHistory() public {
        uint256 tokenId = _mintAndActivate(alice, 0);
        uint256 bobToken = _mintAndActivate(bob, 1);
        _notify(0, 10 ether);
        _notify(1, 100 ether);
        vm.warp(block.timestamp + 30 days);
        vm.prank(alice);
        mandates.rebalance(tokenId, 1);
        assertEq(assets[0].balanceOf(alice), 10 ether);
        assertEq(rewards.pending(tokenId, 1), 0);
        _notify(1, 20 ether);
        vm.prank(alice);
        mandates.claim(tokenId);
        assertEq(assets[1].balanceOf(alice), 10 ether);
        assertEq(rewards.pending(bobToken, 1), 110 ether);
    }

    function testAMMInventoryStopsAccrualAndResumesAtCurrentIndex() public {
        uint256 tokenId = _mintAndActivate(alice, 2);
        vm.startPrank(alice);
        nft.approve(address(amm), tokenId);
        amm.sellNFT(tokenId, 14_400 ether);
        vm.stopPrank();
        assertEq(mandates.activeCount(2), 0);
        assertEq(amm.inventoryLength(), 1);
        assertEq(desk.balanceOf(address(staking)), 420 ether);

        uint256 bobToken = _mintAndActivate(bob, 2);
        _notify(2, 50 ether);
        vm.startPrank(bob);
        desk.approve(address(amm), type(uint256).max);
        amm.buySpecificNFT(tokenId, 16_200 ether);
        vm.stopPrank();
        assertEq(mandates.activeCount(2), 2);
        assertEq(rewards.pending(tokenId, 2), 0);
        assertEq(rewards.pending(bobToken, 2), 50 ether);
    }

    function testStakingKeepsETFBeneficiaryAndEnforcesCooldown() public {
        uint256 tokenId = _mintAndActivate(alice, 3);
        vm.startPrank(alice);
        nft.approve(address(staking), tokenId);
        staking.stake(tokenId);
        vm.stopPrank();
        assertEq(ownership.beneficialOwner(tokenId), alice);
        _notify(3, 25 ether);
        vm.prank(alice);
        mandates.claim(tokenId);
        assertEq(assets[3].balanceOf(alice), 25 ether);

        vm.prank(alice);
        staking.startWithdrawal(tokenId);
        vm.prank(alice);
        vm.expectRevert(DeskStakingVault.CooldownActive.selector);
        staking.withdraw(tokenId);
        vm.warp(block.timestamp + 24 hours);
        vm.prank(alice);
        staking.withdraw(tokenId);
        assertEq(nft.ownerOf(tokenId), alice);
    }

    function testLoanRepaymentAndBoundaryLiquidation() public {
        uint256 tokenId = _mintAndActivate(alice, 4);
        vm.startPrank(alice);
        nft.approve(address(loans), tokenId);
        loans.borrow(tokenId, 7 days);
        vm.stopPrank();
        assertEq(ownership.beneficialOwner(tokenId), alice);
        uint256 due = loans.interestDue(tokenId);
        vm.startPrank(alice);
        desk.approve(address(loans), type(uint256).max);
        loans.repay(tokenId);
        vm.stopPrank();
        assertGt(due, 0);
        assertEq(nft.ownerOf(tokenId), alice);

        uint256 second = _mintAndActivate(bob, 4);
        vm.startPrank(bob);
        nft.approve(address(loans), second);
        loans.borrow(second, 7 days);
        vm.stopPrank();
        (,, uint40 dueAt,) = loans.loans(second);
        vm.warp(uint256(dueAt) + 3 days);
        vm.expectRevert(DeskLoanVault.NotLiquidatable.selector);
        loans.liquidate(second);
        vm.warp(block.timestamp + 1);
        uint256 liquidatorBefore = desk.balanceOf(liquidator);
        uint256 borrowerBefore = desk.balanceOf(bob);
        vm.prank(liquidator);
        loans.liquidate(second);
        assertEq(desk.balanceOf(liquidator) - liquidatorBefore, 150 ether);
        assertEq(desk.balanceOf(bob) - borrowerBefore, 6_750 ether);
        assertEq(nft.ownerOf(second), address(amm));
        assertEq(amm.inventoryLength(), 1);
    }

    function testEmergencyPauseDoesNotBlockClaimsOrRepayment() public {
        uint256 tokenId = _mintAndActivate(alice, 0);
        _notify(0, 5 ether);
        mandates.pause();
        vm.prank(alice);
        mandates.claim(tokenId);
        assertEq(assets[0].balanceOf(alice), 5 ether);

        mandates.unpause();
        vm.startPrank(alice);
        nft.approve(address(loans), tokenId);
        loans.borrow(tokenId, 7 days);
        desk.approve(address(loans), type(uint256).max);
        vm.stopPrank();
        loans.pause();
        vm.prank(alice);
        loans.repay(tokenId);
        assertEq(nft.ownerOf(tokenId), alice);
    }

    function testAMMOpeningIsOneWayAndSecondSaleStillWorks() public {
        uint256 first = _mintAndActivate(alice, 0);
        uint256 second = _mintAndActivate(bob, 1);
        vm.startPrank(alice);
        nft.approve(address(amm), first);
        amm.sellNFT(first, 14_400 ether);
        vm.stopPrank();
        assertTrue(amm.isOpen());
        assertLt(desk.balanceOf(address(amm)), amm.OPENING_RESERVE());

        vm.startPrank(bob);
        nft.approve(address(amm), second);
        amm.sellNFT(second, 14_400 ether);
        vm.stopPrank();
        assertEq(amm.inventoryLength(), 2);
    }

    function testRandomBuyCommitsPaymentBeforeFutureBlockSelection() public {
        uint256 first = _mintAndActivate(alice, 0);
        uint256 second = _mintAndActivate(bob, 1);
        vm.startPrank(alice);
        nft.approve(address(amm), first);
        amm.sellNFT(first, 14_400 ether);
        vm.stopPrank();
        vm.startPrank(bob);
        nft.approve(address(amm), second);
        amm.sellNFT(second, 14_400 ether);
        vm.stopPrank();

        bytes32 commitment = keccak256("deskfolk-random-commitment");
        vm.startPrank(creator);
        desk.approve(address(amm), 15_600 ether);
        amm.requestRandomNFT(commitment, 15_600 ether);
        vm.stopPrank();
        (uint64 selectionBlock,,) = amm.randomRequests(creator);
        vm.roll(uint256(selectionBlock) + 1);
        uint256 stakingBefore = desk.balanceOf(address(staking));
        uint256 creatorBefore = desk.balanceOf(creator);
        vm.prank(liquidator);
        uint256 bought = amm.finalizeRandomNFT(creator);
        assertEq(nft.ownerOf(bought), creator);
        assertEq(desk.balanceOf(liquidator), 10 ether);
        assertEq(desk.balanceOf(address(staking)) - stakingBefore, 420 ether);
        assertEq(desk.balanceOf(creator) - creatorBefore, 60 ether);
        assertEq(amm.outstandingRandomRequests(), 0);
    }

    function testSpecificBuyCannotConsumeInventoryReservedForRandomRequest() public {
        uint256 tokenId = _mintAndActivate(alice, 0);
        vm.startPrank(alice);
        nft.approve(address(amm), tokenId);
        amm.sellNFT(tokenId, 14_400 ether);
        vm.stopPrank();

        vm.startPrank(creator);
        desk.approve(address(amm), 15_600 ether);
        amm.requestRandomNFT(keccak256("reserved-inventory"), 15_600 ether);
        vm.stopPrank();

        vm.startPrank(bob);
        desk.approve(address(amm), 16_200 ether);
        vm.expectRevert(DeskAMM.InventoryReserved.selector);
        amm.buySpecificNFT(tokenId, 16_200 ether);
        vm.stopPrank();

        (uint64 selectionBlock,,) = amm.randomRequests(creator);
        vm.roll(uint256(selectionBlock) + 1);
        amm.finalizeRandomNFT(creator);
        assertEq(nft.ownerOf(tokenId), creator);
    }

    function testAllowlistedModuleCannotInventCustodyOrRedirectRewards() public {
        uint256 tokenId = _mintAndActivate(alice, 0);
        _notify(0, 10 ether);
        ownership.setModule(liquidator, true);
        mandates.setModule(liquidator, true);

        vm.prank(liquidator);
        vm.expectRevert(BeneficialOwnerRegistry.CustodyNotHeld.selector);
        ownership.enterCustody(tokenId, liquidator);

        vm.prank(liquidator);
        vm.expectRevert(MandateRegistry.NotModule.selector);
        mandates.settle(tokenId);
        vm.prank(alice);
        mandates.claim(tokenId);
        assertEq(assets[0].balanceOf(alice), 10 ether);
    }
}
