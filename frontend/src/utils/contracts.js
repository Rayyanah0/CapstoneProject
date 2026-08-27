// This file connects your frontend to your smart contracts
import { ethers } from 'ethers';

// TODO: Replace these with your deployed contract addresses
export const ADDRESSES = {
    USDC: '0x0000000000000000000000000000000000000000',
    WETH: '0x0000000000000000000000000000000000000000',
    SWAP_STAKE: '0x0000000000000000000000000000000000000000',
    STAKING: '0x0000000000000000000000000000000000000000'
};

// The ABI (Application Binary Interface) tells ethers how to talk to your contract
export const TOKEN_ABI = [
    'function approve(address spender, uint256 amount) returns (bool)',
    'function balanceOf(address account) view returns (uint256)',
    'function faucet()',
    'function decimals() view returns (uint8)'
];

export const DEX_ABI = [
    'function addLiquidity(uint256 amount0, uint256 amount1) returns (uint256)',
    'function swap(address tokenIn, uint256 amountIn, uint256 minOut) returns (uint256)',
    'function getPrice(address tokenIn, uint256 amountIn) view returns (uint256)',
    'function balanceOf(address account) view returns (uint256)',
    'function approve(address spender, uint256 amount) returns (bool)'
];

export const STAKING_ABI = [
    'function stake(uint256 amount)',
    'function unstake(uint256 amount)',
    'function claimRewards()',
    'function staked(address user) view returns (uint256)',
    'function pendingReward(address user) view returns (uint256)'
];

// Helper functions to get contracts
export function getSigner() {
    const provider = new ethers.providers.Web3Provider(window.ethereum);
    return provider.getSigner();
}

export function getDexContract() {
    return new ethers.Contract(ADDRESSES.SWAP_STAKE, DEX_ABI, getSigner());
}

export function getStakingContract() {
    return new ethers.Contract(ADDRESSES.STAKING, STAKING_ABI, getSigner());
}

export function getTokenContract(address) {
    return new ethers.Contract(address, TOKEN_ABI, getSigner());
}