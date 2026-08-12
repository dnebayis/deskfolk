// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IRewardSink {
    function notifyReward(uint256 amount) external;
    function totalStaked() external view returns (uint256);
}
