// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import "../Base.sol";
import { Properties } from "../Properties.sol";

/// @notice Handles the interaction with RevenueRouter
abstract contract RevenueRouterHandler is Properties {
    // ――――――――――――――――――――――――― Clamped ――――――――――――――――――――――――――

    function revenueRouter_route_clamped(uint256 amount) public {
        uint256 balance = quote.balanceOf(actor);
        if (balance < 10e6) return;
        amount = clampBetween(amount, 10e6, balance);
        revenueRouter_route(amount);
    }

    function revenueRouter_harvestAll_clamped(address[5] memory adapters, uint256[5] memory minOuts)
        public
    {
        if (router.pendingETFQuote() < router.minimumHarvest() || mandates.totalAccruing() == 0) {
            return;
        }
        skipTime(1 days);
        uint256 amount = router.pendingETFQuote();
        uint256 total = mandates.totalAccruing();
        for (uint8 lane; lane < 5; ++lane) {
            adapters[lane] = address(adapter);
            adapter.setRate(address(quote), address(etfs[lane]), 1e30);
            uint256 budget = amount * mandates.activeCount(lane) / total;
            minOuts[lane] = budget * 1e12 * 99 / 100;
        }
        revenueRouter_harvestAll(adapters, minOuts);
    }

    function revenueRouter_secondary(uint8 selector, uint256 arg0, uint256 arg1, address arg2)
        public
    {
        selector = uint8(selector % 1);
        if (selector == 0) _revenueRouter_executeBuyback(uint8(arg0), arg2, arg1);
    }

    // ―――――――――――――――――――――――― Unclamped ―――――――――――――――――――――――――

    function revenueRouter_route(uint256 amount) public asActor {
        RouteState memory beforeState = RouteState({
            actorQuote: quote.balanceOf(actor),
            adminQuote: quote.balanceOf(admin),
            routerQuote: quote.balanceOf(address(router)),
            pendingETF: router.pendingETFQuote(),
            ammBuyback: router.ammBuybackQuote(),
            loanBuyback: router.loanBuybackQuote()
        });
        bool hadAccruing = mandates.totalAccruing() != 0;
        router.route(amount);
        property_routeConservation(amount, hadAccruing, beforeState);
    }

    function revenueRouter_harvestAll(address[5] memory adapters, uint256[5] memory minOuts)
        public
        asActor
    {
        HarvestState memory beforeState;
        beforeState.pendingETF = router.pendingETFQuote();
        beforeState.routerQuote = quote.balanceOf(address(router));
        for (uint8 lane; lane < 5; ++lane) {
            beforeState.indexes[lane] = rewards.rewardIndex(lane);
            beforeState.vaultBalances[lane] = etfs[lane].balanceOf(address(rewards));
            beforeState.counts[lane] = mandates.activeCount(lane);
        }
        router.harvestAll(adapters, minOuts);
        property_harvestTransition(beforeState);
    }

    function _revenueRouter_executeBuyback(uint8 bucket, address, uint256) internal {
        bucket = bucket % 2 == 0 ? 5 : 6;
        uint256 amount = bucket == 5 ? router.ammBuybackQuote() : router.loanBuybackQuote();
        if (amount < router.minimumHarvest()) return;
        skipTime(1 days);
        adapter.setRate(address(quote), address(desk), 1e30);
        vm.prank(actor);
        router.executeBuyback(bucket, address(adapter), amount * 1e12 * 99 / 100);
    }
}
