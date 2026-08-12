// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { ERC20 } from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import { ERC20Burnable } from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import { ERC20Permit } from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";

contract DESKToken is ERC20, ERC20Burnable, ERC20Permit {
    uint256 public constant INITIAL_SUPPLY = 1_000_000_000 ether;

    constructor(address launchRecipient) ERC20("Deskfolk", "DESK") ERC20Permit("Deskfolk") {
        if (launchRecipient == address(0)) revert ERC20InvalidReceiver(address(0));
        _mint(launchRecipient, INITIAL_SUPPLY);
    }
}
