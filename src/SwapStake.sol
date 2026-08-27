// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract SwapStake is ERC20 {
    // Custom errors
    error InvalidAmount();
    error InsufficientOutput();

    // Tokens
    IERC20 public immutable token0;
    IERC20 public immutable token1;

    // Reserves (packed for gas)
    uint112 public reserve0;
    uint112 public reserve1;

    // Fees
    uint256 public pendingFees;
    address public stakingContract;

    // Events
    event Swap(address indexed user, address tokenIn, uint256 amountIn, uint256 amountOut);
    event LiquidityAdded(address indexed user, uint256 amount0, uint256 amount1, uint256 lpMinted);
    event LiquidityRemoved(address indexed user, uint256 amount0, uint256 amount1, uint256 lpBurned);

    constructor(address _token0, address _token1) 
        ERC20("SwapStake LP", "LP") 
    {
        token0 = IERC20(_token0);
        token1 = IERC20(_token1);
    }

    // Only staking contract can call
    modifier onlyStaking() {
        require(msg.sender == stakingContract, "not staking contract");
        _;
    }

    function setStakingContract(address _staking) external {
        require(stakingContract == address(0), "already set");
        stakingContract = _staking;
    }

    // Add liquidity
    function addLiquidity(uint256 amount0, uint256 amount1) external returns (uint256 lpMinted) {
        uint256 _totalLp = totalSupply();

        if (_totalLp == 0) {
            // First deposit: use square root
            lpMinted = sqrt(amount0 * amount1) - 1000;
        } else {
            // Later deposits: proportional to reserves
            lpMinted = min(
                (amount0 * _totalLp) / reserve0,
                (amount1 * _totalLp) / reserve1
            );
        }

        require(lpMinted > 0, "no liquidity minted");

        // Take tokens
        token0.transferFrom(msg.sender, address(this), amount0);
        token1.transferFrom(msg.sender, address(this), amount1);

        // Update state
        reserve0 += uint112(amount0);
        reserve1 += uint112(amount1);
        
        // Mint LP tokens to user
        _mint(msg.sender, lpMinted);

        emit LiquidityAdded(msg.sender, amount0, amount1, lpMinted);
    }

    // Remove liquidity
    function removeLiquidity(uint256 lpAmount) external returns (uint256 amount0, uint256 amount1) {
        require(balanceOf(msg.sender) >= lpAmount, "not enough LP");

        amount0 = (lpAmount * reserve0) / totalSupply();
        amount1 = (lpAmount * reserve1) / totalSupply();

        // Burn LP tokens
        _burn(msg.sender, lpAmount);

        // Update reserves
        reserve0 -= uint112(amount0);
        reserve1 -= uint112(amount1);

        // Return tokens
        token0.transfer(msg.sender, amount0);
        token1.transfer(msg.sender, amount1);

        emit LiquidityRemoved(msg.sender, amount0, amount1, lpAmount);
    }

    // Swap
    function swap(address tokenIn, uint256 amountIn, uint256 minOut) external returns (uint256 amountOut) {
    require(tokenIn == address(token0) || tokenIn == address(token1), "invalid token");
    require(amountIn > 0, "amount must be > 0");

    bool isToken0 = tokenIn == address(token0);
    
    (uint112 reserveIn, uint112 reserveOut) = isToken0 
        ? (reserve0, reserve1) 
        : (reserve1, reserve0);

    uint256 amountInWithFee = amountIn * 997;
    amountOut = (amountInWithFee * reserveOut) / (reserveIn * 1000 + amountInWithFee);

    require(amountOut >= minOut, "slippage too high");

    uint256 fee = (amountIn * 3) / 1000;
    pendingFees += fee;

    IERC20(tokenIn).transferFrom(msg.sender, address(this), amountIn);
    
    if (isToken0) {
        token1.transfer(msg.sender, amountOut);
        reserve0 += uint112(amountIn - fee);  // Fee stays as free balance
        reserve1 -= uint112(amountOut);
    } else {
        token0.transfer(msg.sender, amountOut);
        reserve1 += uint112(amountIn - fee);  // Fee stays as free balance
        reserve0 -= uint112(amountOut);
    }

    emit Swap(msg.sender, tokenIn, amountIn, amountOut);
}
    
    // Get price quote
    function getPrice(address tokenIn, uint256 amountIn) external view returns (uint256) {
        bool isToken0 = tokenIn == address(token0);
        
        (uint256 reserveIn, uint256 reserveOut) = isToken0 
            ? (reserve0, reserve1) 
            : (reserve1, reserve0);

        uint256 amountInWithFee = amountIn * 997;
        return (amountInWithFee * reserveOut) / (reserveIn * 1000 + amountInWithFee);
    }

    // Staking contract takes fees
    function takeFees() external onlyStaking returns (uint256 fees) {
        fees = pendingFees;
        pendingFees = 0;
        token0.transfer(msg.sender, fees);
    }

    // Internal helpers
    function sqrt(uint256 y) internal pure returns (uint256 z) {
        if (y > 3) {
            z = y;
            uint256 x = y / 2 + 1;
            while (x < z) {
                z = x;
                x = (y / x + x) / 2;
            }
        } else if (y != 0) {
            z = 1;
        }
    }

    function min(uint256 x, uint256 y) internal pure returns (uint256) {
        return x < y ? x : y;
    }

    function getReserves() external view returns (uint112, uint112) {
        return (reserve0, reserve1);
    }
}