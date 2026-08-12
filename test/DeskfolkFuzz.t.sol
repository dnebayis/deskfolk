// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Test } from "forge-std/Test.sol";
import { DESKToken } from "../src/DESKToken.sol";

contract DeskfolkFuzzTest is Test {
    function testFuzzBurnConservesSupply(uint96 amount) public {
        DESKToken token = new DESKToken(address(this));
        uint256 burnAmount = bound(uint256(amount), 1, token.totalSupply());
        uint256 beforeSupply = token.totalSupply();
        token.burn(burnAmount);
        assertEq(token.totalSupply(), beforeSupply - burnAmount);
    }
}
