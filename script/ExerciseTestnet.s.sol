// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Script } from "forge-std/Script.sol";
import { DESKToken } from "../src/DESKToken.sol";
import { DeskfolkNFT } from "../src/DeskfolkNFT.sol";
import { MandateRegistry } from "../src/MandateRegistry.sol";
import { RevenueRouter } from "../src/RevenueRouter.sol";
import { DeskAMM } from "../src/DeskAMM.sol";
import { DeskStakingVault } from "../src/DeskStakingVault.sol";
import { DeskLoanVault } from "../src/DeskLoanVault.sol";
import { MockERC20 } from "../src/mocks/MockERC20.sol";
import { MockSwapAdapter } from "../src/mocks/MockSwapAdapter.sol";

contract ExerciseTestnet is Script {
    DESKToken constant DESK = DESKToken(0x078B6B5d7E1e9e413246d81c0E71D44df33565C3);
    DeskfolkNFT constant NFT = DeskfolkNFT(0xFf56a8411661d4A3fAAc3cfd6F04764ea19a9D5D);
    MandateRegistry constant MANDATES = MandateRegistry(0x48865073DAe8f7Ba64D3F55E68F4C08E4D91314B);
    RevenueRouter constant ROUTER = RevenueRouter(0xa2b2a12959aD5D4872915e3bbd82fB66511eDF15);
    DeskAMM constant AMM = DeskAMM(0xE5C42b952C0E9c549c50bA29dEBC12698df26165);
    DeskStakingVault constant STAKING =
        DeskStakingVault(0xD269E805ec4B06C610220fA6375312b97E013dc0);
    DeskLoanVault constant LOANS = DeskLoanVault(0x673e71a24485d2c76d89ad9F564a501513CAe366);
    MockERC20 constant QUOTE = MockERC20(0xd09F17D91a441814BEC10401FDE2Ab285FD0BD2B);
    MockERC20 constant SGOV = MockERC20(0xaE1a43c6c3f9a1C7f23B150C4aA399760f532376);
    MockERC20 constant QQQ = MockERC20(0x6b76FD0CF2eEbCcA5aD6B814bb2b3BE79E62f4A5);
    MockSwapAdapter constant ADAPTER = MockSwapAdapter(0x8606F9D831f29491997ba7496271B9E55d754008);

    function run() external {
        require(block.chainid == 46_630, "Robinhood testnet only");
        address deployer = vm.envAddress("DEPLOYER_ADDRESS");
        uint256 phase = vm.envUint("EXERCISE_PHASE");

        if (phase == 1) {
            _setupAndHarvest(deployer);
        } else if (phase == 2) {
            _settleAndExerciseMarket();
        } else {
            revert("EXERCISE_PHASE must be 1 or 2");
        }
    }

    function _setupAndHarvest(address deployer) internal {
        require(NFT.totalSupply() == 0, "exercise already started");

        vm.startBroadcast();
        NFT.mint{ value: NFT.MINT_PRICE() * 2 }(2);
        DESK.approve(address(MANDATES), type(uint256).max);
        MANDATES.activate(1, 0); // SGOV
        MANDATES.activate(2, 2); // QQQ

        QUOTE.mint(deployer, 1_000e6);
        QUOTE.approve(address(ROUTER), 1_000e6);
        ROUTER.route(1_000e6);

        SGOV.mint(address(ADAPTER), 1_000 ether);
        QQQ.mint(address(ADAPTER), 1_000 ether);
        ADAPTER.setRate(address(QUOTE), address(SGOV), 1e30);
        ADAPTER.setRate(address(QUOTE), address(QQQ), 1e30);
        address[5] memory adapters;
        uint256[5] memory minOuts;
        adapters[0] = address(ADAPTER);
        adapters[2] = address(ADAPTER);
        minOuts[0] = 297 ether;
        minOuts[2] = 297 ether;
        ROUTER.harvestAll(adapters, minOuts);
        vm.stopBroadcast();
    }

    function _settleAndExerciseMarket() internal {
        require(NFT.totalSupply() == 2, "phase 1 incomplete");

        vm.startBroadcast();
        NFT.finalizeSeed(1);
        NFT.finalizeSeed(2);
        MANDATES.claim(1);

        NFT.approve(address(AMM), 1);
        AMM.sellNFT(1, 14_400 ether);
        DESK.approve(address(AMM), 16_200 ether);
        AMM.buySpecificNFT(1, 16_200 ether);

        NFT.approve(address(STAKING), 1);
        STAKING.stake(1);

        NFT.approve(address(LOANS), 2);
        LOANS.borrow(2, 7 days);
        DESK.approve(address(LOANS), type(uint256).max);
        LOANS.repay(2);
        vm.stopBroadcast();
    }
}
