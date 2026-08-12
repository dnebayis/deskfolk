// SPDX-License-Identifier: MIT
pragma solidity >=0.6.2 <0.9.0;

import { Actor } from "./Actor.sol";
import { Clamp } from "./utils/Clamp.sol";
import { DecimalPrinter } from "./utils/DecimalPrinter.sol";
import { Deployer } from "./utils/Deployer.sol";
import { vm } from "./utils/Hevm.sol";
import { Logger } from "./utils/Logger.sol";
import { Math } from "./utils/Math.sol";
import { StringUtils } from "./utils/StringUtils.sol";
import { EnumerableSet } from "./utils/EnumerableSet.sol";
import { DESKToken } from "../../src/DESKToken.sol";
import { DeskfolkNFT } from "../../src/DeskfolkNFT.sol";
import { DeskfolkRenderer } from "../../src/DeskfolkRenderer.sol";
import { BeneficialOwnerRegistry } from "../../src/BeneficialOwnerRegistry.sol";
import { MandateRegistry } from "../../src/MandateRegistry.sol";
import { ETFRewardVault } from "../../src/ETFRewardVault.sol";
import { RevenueRouter } from "../../src/RevenueRouter.sol";
import { DeskStakingVault } from "../../src/DeskStakingVault.sol";
import { DeskAMM } from "../../src/DeskAMM.sol";
import { DeskLoanVault } from "../../src/DeskLoanVault.sol";
import { MockERC20 as ProtocolMockERC20 } from "../../src/mocks/MockERC20.sol";
import { MockSwapAdapter } from "../../src/mocks/MockSwapAdapter.sol";

/// @notice Base contract with state variables and setup functions
abstract contract Base is StringUtils, Clamp, Deployer, Math {
    using DecimalPrinter for uint256;

    string[] internal ACTOR_LABELS = ["Alice", "Bob", "Charlie"];
    uint256 internal constant BLOCK_INTERVAL = 12 seconds;
    uint256 internal constant INITIAL_ETH_BALANCE = 1_000 ether;
    uint256 internal constant INITIAL_TOKEN_BALANCE = 10_000_000 ether;

    // ―――――――――――――――――――――――――― Ghosts ――――――――――――――――――――――――――

    struct Ghosts {
        uint256 activationBurns;
        uint256 rebalanceBurns;
        bool seenAMMOpened;
    }

    Ghosts internal ghosts;

    // ―――――――――――――――――――――――――― Actors ――――――――――――――――――――――――――

    address[] internal actors;
    address internal actor;
    address internal admin;

    modifier asActor() virtual {
        vm.startPrank(actor);
        _;
        vm.stopPrank();
    }

    modifier asAdmin() virtual {
        vm.startPrank(admin);
        _;
        vm.stopPrank();
    }

    // ―――――――――――――――――――――――― Contracts ―――――――――――――――――――――――――

    DESKToken public desk;
    DeskfolkNFT public nft;
    DeskfolkRenderer public renderer;
    BeneficialOwnerRegistry public ownership;
    MandateRegistry public mandates;
    ETFRewardVault public rewards;
    RevenueRouter public router;
    DeskStakingVault public staking;
    DeskAMM public amm;
    DeskLoanVault public loans;
    ProtocolMockERC20 public quote;
    ProtocolMockERC20[5] public etfs;
    MockSwapAdapter public adapter;

    // ―――――――――――――――――――――――――― Setup ―――――――――――――――――――――――――――

    function setup() internal {
        setupActors();

        desk = new DESKToken(admin);
        nft = new DeskfolkNFT(admin, payable(actors[0]));
        ownership = new BeneficialOwnerRegistry(address(nft), admin);
        mandates = new MandateRegistry(address(desk), address(ownership), admin);
        quote = new ProtocolMockERC20("Mock USD", "mUSD", 6);

        address[5] memory assets;
        for (uint256 i; i < 5; ++i) {
            etfs[i] = new ProtocolMockERC20("Mock ETF", "mETF", 18);
            assets[i] = address(etfs[i]);
        }

        rewards = new ETFRewardVault(assets, admin);
        rewards.setRegistry(address(mandates));
        mandates.setRewardVault(address(rewards));
        renderer = new DeskfolkRenderer(address(mandates));
        nft.setRenderer(address(renderer));

        staking = new DeskStakingVault(address(desk), address(nft), address(ownership), admin);
        amm = new DeskAMM(
            address(desk),
            address(nft),
            address(ownership),
            address(mandates),
            address(staking),
            admin,
            admin
        );
        loans = new DeskLoanVault(
            address(desk),
            address(nft),
            address(ownership),
            address(mandates),
            address(staking),
            address(amm),
            admin,
            admin
        );
        router = new RevenueRouter(
            address(quote),
            address(desk),
            address(mandates),
            address(rewards),
            admin,
            address(amm),
            address(loans),
            admin,
            10e6,
            admin
        );
        adapter = new MockSwapAdapter();

        ownership.setModule(address(staking), true);
        ownership.setModule(address(amm), true);
        ownership.setModule(address(loans), true);
        mandates.setModule(address(amm), true);
        mandates.setModule(address(loans), true);
        router.setAdapter(address(adapter), true);

        require(desk.transfer(address(amm), 1_500_000 ether), "AMM funding failed");
        require(desk.transfer(address(loans), 500_000 ether), "loan funding failed");

        for (uint256 i; i < 5; ++i) {
            etfs[i].mint(address(adapter), 100_000_000 ether);
            adapter.setRate(address(quote), address(etfs[i]), 1e30);
        }
        require(desk.transfer(address(adapter), 100_000_000 ether), "adapter DESK funding failed");
        adapter.setRate(address(quote), address(desk), 1e30);

        for (uint256 i; i < actors.length; ++i) {
            address user = actors[i];
            require(desk.transfer(user, INITIAL_TOKEN_BALANCE), "actor DESK funding failed");
            quote.mint(user, 100_000_000e6);
            router.setFeeSource(user, true);

            vm.startPrank(user);
            desk.approve(address(mandates), type(uint256).max);
            desk.approve(address(amm), type(uint256).max);
            desk.approve(address(staking), type(uint256).max);
            desk.approve(address(loans), type(uint256).max);
            quote.approve(address(router), type(uint256).max);
            nft.setApprovalForAll(address(amm), true);
            nft.setApprovalForAll(address(staking), true);
            nft.setApprovalForAll(address(loans), true);
            vm.stopPrank();
        }
    }

    function setupActors() internal {
        admin = address(this);
        vm.label(admin, "Admin");

        for (uint256 i; i < ACTOR_LABELS.length; i++) {
            address _actor = address(new Actor{ value: INITIAL_ETH_BALANCE }());
            actors.push(_actor);
            if (ACTOR_LABELS.length > i) {
                vm.label(_actor, ACTOR_LABELS[i]);
            }
        }
        actor = actors[0];
    }

    // ――――――――――――――――――――――――― Helpers ――――――――――――――――――――――――――

    // Maps an arbitrary address to an actor address
    function toActor(address addy) internal view returns (address) {
        return actors[uint256(uint160(addy)) % actors.length];
    }

    // Maps an arbitrary address to an actor address that is different from the current actor
    function toActorNotCurrent(address addy) internal view returns (address) {
        address _actor = actors[uint256(uint160(addy)) % actors.length];
        if (_actor == actor) {
            _actor = actors[(uint256(uint160(addy)) + 1) % actors.length];
        }
        return _actor;
    }

    // Sums the native token balances of all actors
    function sumActorsBalances() internal view returns (uint256 sumOfBalances) {
        for (uint256 i; i < actors.length; i++) {
            sumOfBalances += actors[i].balance;
        }
    }

    // Sums the ERC-20 token balances of all actors for a given token
    function sumActorsERC20Balances(address _token) internal view returns (uint256 sumOfBalances) {
        for (uint256 i; i < actors.length; i++) {
            bytes memory data = abi.encodeWithSignature("balanceOf(address)", actors[i]);
            (bool success, bytes memory result) = _token.staticcall(data);
            require(success, "sumActorsERC20Balances: failed to get balance");
            sumOfBalances += abi.decode(result, (uint256));
        }
    }

    function skipBlocks(uint256 blocks) internal {
        vm.roll(block.number + blocks);
        vm.warp(block.timestamp + blocks * BLOCK_INTERVAL);
    }

    function skipTime(uint256 time) internal {
        uint256 blocks = (time + BLOCK_INTERVAL - 1) / BLOCK_INTERVAL;
        vm.roll(block.number + blocks);
        vm.warp(block.timestamp + time);
    }

    function ownedToken(address owner, bool requireActive) internal view returns (uint256) {
        uint256 supply = nft.totalSupply();
        for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
            if (nft.ownerOf(tokenId) == owner && (!requireActive || mandates.isActive(tokenId))) {
                return tokenId;
            }
        }
        return 0;
    }

    function inactiveOwnedToken(address owner) internal view returns (uint256) {
        uint256 supply = nft.totalSupply();
        for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
            if (nft.ownerOf(tokenId) == owner && !mandates.isActive(tokenId)) return tokenId;
        }
        return 0;
    }

    function stakedToken(address depositor) internal view returns (uint256) {
        uint256 supply = nft.totalSupply();
        for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
            (address owner,,) = staking.stakes(tokenId);
            if (owner == depositor) return tokenId;
        }
        return 0;
    }

    function loanToken(address borrower) internal view returns (uint256) {
        uint256 supply = nft.totalSupply();
        for (uint256 tokenId = 1; tokenId <= supply; ++tokenId) {
            (address owner,,,) = loans.loans(tokenId);
            if (owner == borrower) return tokenId;
        }
        return 0;
    }
}
