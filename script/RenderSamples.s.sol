// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Script } from "forge-std/Script.sol";
import { DESKToken } from "../src/DESKToken.sol";
import { DeskfolkNFT } from "../src/DeskfolkNFT.sol";
import { DeskfolkRenderer } from "../src/DeskfolkRenderer.sol";
import { BeneficialOwnerRegistry } from "../src/BeneficialOwnerRegistry.sol";
import { MandateRegistry } from "../src/MandateRegistry.sol";
import { ETFRewardVault } from "../src/ETFRewardVault.sol";
import { MockERC20 } from "../src/mocks/MockERC20.sol";

contract RenderSamples is Script {
    function run() external {
        address owner = address(0xBEEF);
        DESKToken desk = new DESKToken(owner);
        DeskfolkNFT nft = new DeskfolkNFT(owner, payable(owner));
        BeneficialOwnerRegistry ownership = new BeneficialOwnerRegistry(address(nft), owner);
        MandateRegistry mandates = new MandateRegistry(address(desk), address(ownership), owner);
        address[5] memory assets;
        for (uint256 i; i < 5; ++i) {
            assets[i] = address(new MockERC20("Mock ETF", "mETF", 18));
        }
        ETFRewardVault vault = new ETFRewardVault(assets, owner);
        vm.startPrank(owner);
        vault.setRegistry(address(mandates));
        mandates.setRewardVault(address(vault));
        DeskfolkRenderer renderer = new DeskfolkRenderer(address(mandates));
        nft.setRenderer(address(renderer));
        vm.stopPrank();

        vm.createDir("artifacts/svg", true);
        uint256 mintPrice = nft.MINT_PRICE();
        address inactiveOwner = address(0x100);
        vm.deal(inactiveOwner, 1 ether);
        vm.prank(inactiveOwner);
        nft.mint{ value: mintPrice }(1);
        vm.roll(block.number + 2);
        nft.finalizeSeed(1);
        vm.writeFile("artifacts/svg/inactive.svg", renderer.svg(1, nft.seedOf(1)));

        string[5] memory names = ["sgov", "spy", "qqq", "soxx", "slv"];
        for (uint8 lane; lane < 5; ++lane) {
            address user = address(uint160(0x200 + lane));
            vm.deal(user, 1 ether);
            vm.prank(owner);
            desk.transfer(user, 22_500 ether);
            vm.startPrank(user);
            nft.mint{ value: mintPrice }(1);
            uint256 tokenId = nft.totalSupply();
            desk.approve(address(mandates), 22_500 ether);
            mandates.activate(tokenId, lane);
            vm.stopPrank();
            vm.roll(block.number + 2);
            nft.finalizeSeed(tokenId);
            vm.writeFile(
                string.concat("artifacts/svg/", names[lane], ".svg"),
                renderer.svg(tokenId, nft.seedOf(tokenId))
            );
        }
    }
}
