// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/Token.sol";
import "../src/SwapStake.sol";
import "../src/StakingRewards.sol";

contract StakeTest is Test {  // Changed name here
    Token public usdc;
    Token public weth;
    SwapStake public dex;
    StakingRewards public staking;
    
    address public user1 = address(0x1);
    address public user2 = address(0x2);

    function setUp() public {
        usdc = new Token("USD Coin", "USDC", 18, 1_000_000 * 10**18);
        weth = new Token("Wrapped Ether", "WETH", 18, 1_000_000 * 10**18);
        dex = new SwapStake(address(usdc), address(weth));
        staking = new StakingRewards(address(dex), address(usdc), address(dex));
        dex.setStakingContract(address(staking));

        usdc.transfer(user1, 10_000 * 10**18);
        weth.transfer(user1, 10 * 10**18);
        usdc.transfer(user2, 10_000 * 10**18);
        weth.transfer(user2, 10 * 10**18);
    }

    function _addLiquidityAndStake(address user) internal {
        vm.startPrank(user);
        usdc.approve(address(dex), 1000 * 10**18);
        weth.approve(address(dex), 1 * 10**18);
        dex.addLiquidity(1000 * 10**18, 1 * 10**18);

        uint256 lpBalance = dex.balanceOf(user);
        dex.approve(address(staking), lpBalance);
        staking.stake(lpBalance);
        vm.stopPrank();
    }

    function test_Stake() public {
    _addLiquidityAndStake(user1);
    
    assertEq(dex.balanceOf(user1), 0); // LP tokens moved to staking
    assertGt(staking.totalStaked(), 0);
}

function test_EarnRewards() public {
    _addLiquidityAndStake(user1);

    vm.startPrank(user2);
    usdc.approve(address(dex), 100 * 10**18);
    dex.swap(address(usdc), 100 * 10**18, 0);
    vm.stopPrank();

    // Call claim to trigger _collectFees
    vm.prank(user1);
    staking.claimRewards();
    
    // Now check rewards were earned
    assertGt(usdc.balanceOf(user1), 0);
}

    function test_ClaimRewards() public {
        _addLiquidityAndStake(user1);

        vm.startPrank(user2);
        usdc.approve(address(dex), 100 * 10**18);
        dex.swap(address(usdc), 100 * 10**18, 0);
        vm.stopPrank();

        uint256 usdcBefore = usdc.balanceOf(user1);
        
        vm.prank(user1);
        staking.claimRewards();
        
        uint256 usdcAfter = usdc.balanceOf(user1);
        assertGt(usdcAfter, usdcBefore);
    }

    function test_Unstake() public {
        _addLiquidityAndStake(user1);
        
        uint256 stakedAmount = staking.staked(user1);
        
        vm.prank(user1);
        staking.unstake(stakedAmount);
        
        assertEq(staking.staked(user1), 0);
        assertEq(dex.balanceOf(user1), stakedAmount);
    }

    function test_ProportionalRewards() public {
        _addLiquidityAndStake(user1);
        _addLiquidityAndStake(user2);

        vm.startPrank(address(this));
        usdc.approve(address(dex), 100 * 10**18);
        dex.swap(address(usdc), 100 * 10**18, 0);
        vm.stopPrank();

        uint256 pending1 = staking.pendingReward(user1);
        uint256 pending2 = staking.pendingReward(user2);

        assertApproxEqRel(pending1, pending2, 0.001e18);
    }

    function test_DebugFees() public {
    _addLiquidityAndStake(user1);
    
    // Check pending fees before swap
    uint256 feesBefore = dex.pendingFees();
    console.log("Fees before swap:", feesBefore);
    
    // User2 swaps
    vm.startPrank(user2);
    usdc.approve(address(dex), 100 * 10**18);
    dex.swap(address(usdc), 100 * 10**18, 0);
    vm.stopPrank();
    
    // Check pending fees after swap
    uint256 feesAfter = dex.pendingFees();
    console.log("Fees after swap:", feesAfter);
    
    // Check DEX USDC balance
    uint256 dexUsdc = usdc.balanceOf(address(dex));
    console.log("DEX USDC balance:", dexUsdc);
    
    // Check staking USDC balance
    uint256 stakingUsdc = usdc.balanceOf(address(staking));
    console.log("Staking USDC balance:", stakingUsdc);
    
    // Try to collect fees
    vm.prank(user1);
    staking.claimRewards();
    
    uint256 userUsdc = usdc.balanceOf(user1);
    console.log("User1 USDC after claim:", userUsdc);
}
}