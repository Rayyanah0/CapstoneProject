// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./SwapStake.sol";

contract StakingRewards {
    error NotEnoughStake();
    error NoRewards();

    IERC20 public immutable lpToken;
    IERC20 public immutable rewardToken;
    SwapStake public immutable dex;

    mapping(address => uint256) public staked;
    mapping(address => uint256) public rewardDebt;

    uint256 public totalStaked;
    uint256 public rewardPerShare;

    event Staked(address indexed user, uint256 amount);
    event Unstaked(address indexed user, uint256 amount);
    event RewardsClaimed(address indexed user, uint256 amount);

    constructor(address _lpToken, address _rewardToken, address _dex) {
        lpToken = IERC20(_lpToken);
        rewardToken = IERC20(_rewardToken);
        dex = SwapStake(_dex);
    }

    function stake(uint256 amount) external {
        require(amount > 0, "amount must be > 0");
        _collectFees();

        lpToken.transferFrom(msg.sender, address(this), amount);

        staked[msg.sender] += amount;
        totalStaked += amount;
        rewardDebt[msg.sender] = (staked[msg.sender] * rewardPerShare) / 1e18;

        emit Staked(msg.sender, amount);
    }

    function unstake(uint256 amount) external {
        require(staked[msg.sender] >= amount, "not enough staked");
        _collectFees();

        uint256 pending = _pendingReward(msg.sender);
        if (pending > 0) {
            rewardToken.transfer(msg.sender, pending);
        }

        staked[msg.sender] -= amount;
        totalStaked -= amount;
        rewardDebt[msg.sender] = (staked[msg.sender] * rewardPerShare) / 1e18;

        lpToken.transfer(msg.sender, amount);

        emit Unstaked(msg.sender, amount);
    }

    function claimRewards() external {
        _collectFees();  // ← MOVED UP

        uint256 pending = _pendingReward(msg.sender);
        require(pending > 0, "no rewards to claim");

        rewardDebt[msg.sender] = (staked[msg.sender] * rewardPerShare) / 1e18;
        rewardToken.transfer(msg.sender, pending);

        emit RewardsClaimed(msg.sender, pending);
    }

    function pendingReward(address user) external view returns (uint256) {
        return _pendingReward(user);
    }

    function _collectFees() internal {
        uint256 fees = dex.takeFees();
        if (fees > 0 && totalStaked > 0) {
            rewardPerShare += (fees * 1e18) / totalStaked;
        }
    }

    function _pendingReward(address user) internal view returns (uint256) {
        return (staked[user] * rewardPerShare) / 1e18 - rewardDebt[user];
    }
}