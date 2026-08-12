// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Script, console2 } from "forge-std/Script.sol";
import { DESKToken } from "../src/DESKToken.sol";
import { DeskfolkNFT } from "../src/DeskfolkNFT.sol";
import { DeskfolkRenderer } from "../src/DeskfolkRenderer.sol";
import { BeneficialOwnerRegistry } from "../src/BeneficialOwnerRegistry.sol";
import { MandateRegistry } from "../src/MandateRegistry.sol";
import { ETFRewardVault } from "../src/ETFRewardVault.sol";
import { RevenueRouter } from "../src/RevenueRouter.sol";
import { DeskStakingVault } from "../src/DeskStakingVault.sol";
import { DeskAMM } from "../src/DeskAMM.sol";
import { DeskLoanVault } from "../src/DeskLoanVault.sol";
import { MockERC20 } from "../src/mocks/MockERC20.sol";
import { MockSwapAdapter } from "../src/mocks/MockSwapAdapter.sol";

contract DeployTestnet is Script {
    function run() external {
        address deployer = vm.envAddress("DEPLOYER_ADDRESS");
        address team = vm.envOr("TEAM_TREASURY", deployer);
        address operations = vm.envOr("OPERATIONS_RESERVE", deployer);
        require(block.chainid == 46_630, "Robinhood testnet only");

        vm.startBroadcast();
        DESKToken desk = new DESKToken(deployer);
        DeskfolkNFT nft = new DeskfolkNFT(deployer, payable(deployer));
        BeneficialOwnerRegistry ownership = new BeneficialOwnerRegistry(address(nft), deployer);
        MandateRegistry mandates = new MandateRegistry(address(desk), address(ownership), deployer);

        MockERC20 quote = new MockERC20("Mock USD", "mUSD", 6);
        address[5] memory assetAddresses;
        string[5] memory symbols = ["mSGOV", "mSPY", "mQQQ", "mSOXX", "mSLV"];
        for (uint256 i; i < 5; ++i) {
            MockERC20 asset = new MockERC20(symbols[i], symbols[i], 18);
            assetAddresses[i] = address(asset);
        }

        ETFRewardVault rewards = new ETFRewardVault(assetAddresses, deployer);
        rewards.setRegistry(address(mandates));
        mandates.setRewardVault(address(rewards));
        DeskfolkRenderer renderer = new DeskfolkRenderer(address(mandates));
        nft.setRenderer(address(renderer));

        DeskStakingVault staking =
            new DeskStakingVault(address(desk), address(nft), address(ownership), deployer);
        DeskAMM amm = new DeskAMM(
            address(desk),
            address(nft),
            address(ownership),
            address(mandates),
            address(staking),
            team,
            deployer
        );
        DeskLoanVault loans = new DeskLoanVault(
            address(desk),
            address(nft),
            address(ownership),
            address(mandates),
            address(staking),
            address(amm),
            team,
            deployer
        );
        RevenueRouter router = new RevenueRouter(
            address(quote),
            address(desk),
            address(mandates),
            address(rewards),
            team,
            address(amm),
            address(loans),
            operations,
            10e6,
            deployer
        );
        MockSwapAdapter adapter = new MockSwapAdapter();

        ownership.setModule(address(staking), true);
        ownership.setModule(address(amm), true);
        ownership.setModule(address(loans), true);
        mandates.setModule(address(amm), true);
        mandates.setModule(address(loans), true);
        router.setAdapter(address(adapter), true);
        router.setFeeSource(deployer, true);

        // Testnet-only reserves make the complete market flow immediately exercisable.
        require(desk.transfer(address(amm), 1_500_000 ether), "AMM reserve transfer failed");
        require(desk.transfer(address(loans), 500_000 ether), "loan reserve transfer failed");
        vm.stopBroadcast();

        console2.log("DESKToken", address(desk));
        console2.log("DeskfolkNFT", address(nft));
        console2.log("DeskfolkRenderer", address(renderer));
        console2.log("BeneficialOwnerRegistry", address(ownership));
        console2.log("MandateRegistry", address(mandates));
        console2.log("ETFRewardVault", address(rewards));
        console2.log("RevenueRouter", address(router));
        console2.log("DeskStakingVault", address(staking));
        console2.log("DeskAMM", address(amm));
        console2.log("DeskLoanVault", address(loans));
        console2.log("MockUSD", address(quote));
        console2.log("MockSwapAdapter", address(adapter));
    }
}
