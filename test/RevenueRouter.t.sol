// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Test } from "forge-std/Test.sol";
import { RevenueRouter } from "../src/RevenueRouter.sol";
import { MockERC20 } from "../src/mocks/MockERC20.sol";
import { MockSwapAdapter } from "../src/mocks/MockSwapAdapter.sol";
import { ETFRewardVault } from "../src/ETFRewardVault.sol";

contract MockMandateCounts {
    uint256[5] public activeCount;
    uint256 public totalAccruing;

    function set(uint256[5] calldata counts) external {
        for (uint256 i; i < 5; ++i) {
            activeCount[i] = counts[i];
            totalAccruing += counts[i];
        }
    }

    function activateInVault(ETFRewardVault vault, uint256 tokenId, uint8 lane) external {
        vault.activateToken(tokenId, lane);
    }
}

contract RevenueRouterTest is Test {
    MockERC20 quote;
    MockERC20 desk;
    MockMandateCounts mandates;
    RevenueRouter router;
    MockSwapAdapter adapter;
    ETFRewardVault vault;
    MockERC20[5] assets;
    address team = makeAddr("team");
    address ops = makeAddr("ops");
    address amm = makeAddr("amm");
    address loan = makeAddr("loan");

    function setUp() public {
        quote = new MockERC20("USD", "USD", 6);
        desk = new MockERC20("DESK", "DESK", 18);
        mandates = new MockMandateCounts();
        address[5] memory assetAddresses;
        for (uint256 i; i < 5; ++i) {
            assets[i] = new MockERC20("ETF", "ETF", 18);
            assetAddresses[i] = address(assets[i]);
        }
        vault = new ETFRewardVault(assetAddresses, address(this));
        vault.setRegistry(address(mandates));
        router = new RevenueRouter(
            address(quote),
            address(desk),
            address(mandates),
            address(vault),
            team,
            amm,
            loan,
            ops,
            1,
            address(this)
        );
        router.setFeeSource(address(this), true);
        adapter = new MockSwapAdapter();
        router.setAdapter(address(adapter), true);
        quote.mint(address(this), 1_000_003);
        quote.approve(address(router), type(uint256).max);
    }

    function testRoutingConservesInputIncludingDust() public {
        uint256[5] memory counts = [uint256(1), 2, 3, 4, 5];
        mandates.set(counts);
        router.route(1_000_003);
        uint256 held =
            router.pendingETFQuote() + router.ammBuybackQuote() + router.loanBuybackQuote();
        assertEq(held + quote.balanceOf(team) + quote.balanceOf(ops), 1_000_003);
        assertEq(quote.balanceOf(team), 250_000);
        assertEq(quote.balanceOf(ops), 50_002);
    }

    function testNoActiveDeskfolkCannotGivePastRevenueToFutureHolder() public {
        router.route(100);
        assertEq(router.pendingETFQuote(), 0);
        assertEq(quote.balanceOf(ops), 65);
    }

    function testBuybackRejectsStaleQuoteAndExcessSlippage() public {
        router.route(1_000_000);
        adapter.setRate(address(quote), address(desk), 1e18);
        desk.mint(address(adapter), 1_000_000);
        vm.warp(block.timestamp + 1 days);
        vm.expectRevert(RevenueRouter.StaleQuote.selector);
        router.executeBuyback(5, address(adapter), 70_000);

        adapter.setRate(address(quote), address(desk), 1e18);
        vm.expectRevert(RevenueRouter.SlippageTooHigh.selector);
        router.executeBuyback(5, address(adapter), 60_000);

        router.executeBuyback(5, address(adapter), 68_600);
        assertEq(desk.balanceOf(amm), 70_000);
    }

    function testETFAllocationAndRewardIndexAreOneAtomicExecution() public {
        uint256[5] memory counts = [uint256(1), 0, 0, 0, 0];
        mandates.set(counts);
        mandates.activateInVault(vault, 1, 0);
        router.route(1_000_000);

        assets[0].mint(address(adapter), 0.6 ether);
        address[5] memory adapters;
        uint256[5] memory minOuts;
        adapters[0] = address(adapter);
        minOuts[0] = 0.588 ether;
        vm.warp(block.timestamp + 1 days);
        adapter.setRate(address(quote), address(assets[0]), 1e30);
        router.harvestAll(adapters, minOuts);

        assertEq(router.pendingETFQuote(), 0);
        assertEq(vault.pending(1, 0), 0.6 ether);
    }
}
