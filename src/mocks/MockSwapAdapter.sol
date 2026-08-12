// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { ISwapAdapter } from "../interfaces/ISwapAdapter.sol";

contract MockSwapAdapter is ISwapAdapter {
    using SafeERC20 for IERC20;
    mapping(address => mapping(address => uint256)) public rate;
    uint256 public quoteTimestamp;

    function setRate(address tokenIn, address tokenOut, uint256 rateE18) external {
        rate[tokenIn][tokenOut] = rateE18;
        quoteTimestamp = block.timestamp;
    }

    function setQuoteTimestamp(uint256 timestamp) external {
        quoteTimestamp = timestamp;
    }

    function quote(address tokenIn, address tokenOut, uint256 amountIn)
        public
        view
        returns (uint256, uint256)
    {
        return (amountIn * rate[tokenIn][tokenOut] / 1e18, quoteTimestamp);
    }

    function swap(
        address tokenIn,
        address tokenOut,
        uint256 amountIn,
        uint256 minOut,
        address recipient
    ) external returns (uint256 amountOut) {
        (amountOut,) = quote(tokenIn, tokenOut, amountIn);
        require(amountOut >= minOut, "slippage");
        IERC20(tokenIn).safeTransferFrom(msg.sender, address(this), amountIn);
        IERC20(tokenOut).safeTransfer(recipient, amountOut);
    }
}
