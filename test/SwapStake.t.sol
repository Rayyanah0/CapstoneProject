// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../src/Token.sol";
import "../src/SwapStake.sol";

contract SwapStakeTest is Test {
    Token public usdc;
    Token public weth;
    SwapStake public dex;
    
    address public user1 = address(0x1);
    address public user2 = address(0x2);

    function setUp() public {
        usdc = new Token("USD Coin", "USDC", 18, 1_000_000 * 10**18);
        weth = new Token("Wrapped Ether", "WETH", 18, 1_000_000 * 10**18);
        dex = new SwapStake(address(usdc), address(weth));

        // Give users tokens
        usdc.transfer(user1, 10_000 * 10**18);
        weth.transfer(user1, 10 * 10**18);
        usdc.transfer(user2, 10_000 * 10**18);
        weth.transfer(user2, 10 * 10**18);
    }

    function test_AddLiquidity() public {
        vm.startPrank(user1);
        usdc.approve(address(dex), 1000 * 10**18);
        weth.approve(address(dex), 1 * 10**18);
        dex.addLiquidity(1000 * 10**18, 1 * 10**18);
        vm.stopPrank();

        (uint112 reserve0, uint112 reserve1) = dex.getReserves();
        assertEq(reserve0, 1000 * 10**18);
        assertEq(reserve1, 1 * 10**18);
    }

    function test_MintLPTokens() public {
    vm.startPrank(user1);
    usdc.approve(address(dex), 1000 * 10**18);
    weth.approve(address(dex), 1 * 10**18);
    dex.addLiquidity(1000 * 10**18, 1 * 10**18);
    vm.stopPrank();

    assertGt(dex.balanceOf(user1), 0);  // Changed from lpBalance
}


    function test_Swap() public {
        // Add liquidity first
        vm.startPrank(user1);
        usdc.approve(address(dex), 1000 * 10**18);
        weth.approve(address(dex), 1 * 10**18);
        dex.addLiquidity(1000 * 10**18, 1 * 10**18);
        vm.stopPrank();

        // User2 swaps
        uint256 price = dex.getPrice(address(usdc), 100 * 10**18);
        
        vm.startPrank(user2);
        usdc.approve(address(dex), 100 * 10**18);
        uint256 wethBefore = weth.balanceOf(user2);
        dex.swap(address(usdc), 100 * 10**18, 0);
        uint256 wethAfter = weth.balanceOf(user2);
        vm.stopPrank();

        assertEq(wethAfter - wethBefore, price);
    }

    function test_AccumulateFees() public {
        // Add liquidity
        vm.startPrank(user1);
        usdc.approve(address(dex), 1000 * 10**18);
        weth.approve(address(dex), 1 * 10**18);
        dex.addLiquidity(1000 * 10**18, 1 * 10**18);
        vm.stopPrank();

        // Swap
        vm.startPrank(user2);
        usdc.approve(address(dex), 100 * 10**18);
        dex.swap(address(usdc), 100 * 10**18, 0);
        vm.stopPrank();

        assertEq(dex.pendingFees(), 0.3 * 10**18);
    }

    function test_RevertOnHighSlippage() public {
        // Add liquidity
        vm.startPrank(user1);
        usdc.approve(address(dex), 1000 * 10**18);
        weth.approve(address(dex), 1 * 10**18);
        dex.addLiquidity(1000 * 10**18, 1 * 10**18);
        vm.stopPrank();

        uint256 price = dex.getPrice(address(usdc), 100 * 10**18);

        vm.startPrank(user2);
        usdc.approve(address(dex), 100 * 10**18);
        vm.expectRevert("slippage too high");
        dex.swap(address(usdc), 100 * 10**18, price + 1);
        vm.stopPrank();
    }

    function test_RemoveLiquidity() public {
    vm.startPrank(user1);
    usdc.approve(address(dex), 1000 * 10**18);
    weth.approve(address(dex), 1 * 10**18);
    dex.addLiquidity(1000 * 10**18, 1 * 10**18);
    
    uint256 lpBalance = dex.balanceOf(user1);  // Changed from lpBalance
    uint256 usdcBefore = usdc.balanceOf(user1);
    uint256 wethBefore = weth.balanceOf(user1);

    dex.removeLiquidity(lpBalance);

    uint256 usdcAfter = usdc.balanceOf(user1);
    uint256 wethAfter = weth.balanceOf(user1);
    vm.stopPrank();

    assertGt(usdcAfter, usdcBefore);
    assertGt(wethAfter, wethBefore);
}
}