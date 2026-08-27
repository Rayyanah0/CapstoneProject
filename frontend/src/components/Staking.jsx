import { useState } from 'react';
import { ethers } from 'ethers';
import { ADDRESSES, getDexContract, getStakingContract } from '../utils/contracts';

function Staking({ account }) {
    const [stakeAmount, setStakeAmount] = useState('');
    const [loading, setLoading] = useState(false);
    const [stakedBalance, setStakedBalance] = useState('0');
    const [pendingRewards, setPendingRewards] = useState('0');

    const inputStyle = {
        width: '100%',
        padding: '15px',
        marginTop: '10px',
        borderRadius: '8px',
        border: 'none',
        background: '#0f3460',
        color: 'white',
        fontSize: '18px'
    };

    const fetchBalances = async () => {
        if (!account) return;
        
        const staking = getStakingContract();
        const staked = await staking.staked(account);
        const pending = await staking.pendingReward(account);
        
        setStakedBalance(ethers.utils.formatEther(staked));
        setPendingRewards(ethers.utils.formatEther(pending));
    };

    const handleStake = async () => {
        if (!stakeAmount || !account) {
            alert('Connect wallet and enter amount');
            return;
        }
        
        try {
            setLoading(true);
            
            const dex = getDexContract();
            const staking = getStakingContract();
            
            const amount = ethers.utils.parseEther(stakeAmount);
            
            // Approve LP tokens
            alert('Step 1: Approving LP tokens...');
            await (await dex.approve(ADDRESSES.STAKING, amount)).wait();
            
            // Stake
            alert('Step 2: Staking...');
            const tx = await staking.stake(amount);
            await tx.wait();
            
            alert('Staked successfully! 🎉');
            fetchBalances();
        } catch (error) {
            alert('Error: ' + error.message);
        } finally {
            setLoading(false);
        }
    };

    const handleClaim = async () => {
        try {
            setLoading(true);
            const staking = getStakingContract();
            
            alert('Claiming rewards...');
            const tx = await staking.claimRewards();
            await tx.wait();
            
            alert('Rewards claimed! 🎉');
            fetchBalances();
        } catch (error) {
            alert('Error: ' + error.message);
        } finally {
            setLoading(false);
        }
    };

    return (
        <div style={{
            background: '#16213e',
            padding: '30px',
            borderRadius: '16px'
        }}>
            <h2 style={{ marginBottom: '20px' }}>Stake LP Tokens</h2>
            
            <div style={{ marginBottom: '20px', color: '#888' }}>
                <p>Staked Balance: {stakedBalance} LP</p>
                <p>Pending Rewards: {pendingRewards} USDC</p>
            </div>
            
            <div style={{ marginBottom: '20px' }}>
                <label>LP Token Amount</label>
                <input
                    type="number"
                    value={stakeAmount}
                    onChange={(e) => setStakeAmount(e.target.value)}
                    placeholder="0.0"
                    style={inputStyle}
                />
            </div>
            
            <button
                onClick={handleStake}
                disabled={!account || loading || !stakeAmount}
                style={{
                    width: '100%',
                    padding: '15px',
                    background: loading ? '#666' : '#00d4ff',
                    color: '#1a1a2e',
                    border: 'none',
                    borderRadius: '8px',
                    fontSize: '18px',
                    fontWeight: 'bold',
                    cursor: 'pointer',
                    marginBottom: '10px'
                }}
            >
                {loading ? 'Processing...' : 'Stake'}
            </button>
            
            <button
                onClick={handleClaim}
                disabled={!account || loading}
                style={{
                    width: '100%',
                    padding: '15px',
                    background: '#4caf50',
                    color: 'white',
                    border: 'none',
                    borderRadius: '8px',
                    fontSize: '18px',
                    fontWeight: 'bold',
                    cursor: 'pointer'
                }}
            >
                Claim Rewards
            </button>
        </div>
    );
}

export default Staking;