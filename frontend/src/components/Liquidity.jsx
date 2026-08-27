import { useState } from 'react';
import { ethers } from 'ethers';
import { ADDRESSES, getDexContract, getTokenContract } from '../utils/contracts';

function Liquidity({ account }) {
    const [amount0, setAmount0] = useState('');
    const [amount1, setAmount1] = useState('');
    const [loading, setLoading] = useState(false);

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

    const handleAddLiquidity = async () => {
        if (!amount0 || !amount1 || !account) {
            alert('Connect wallet and enter amounts');
            return;
        }
        
        try {
            setLoading(true);
            
            const usdc = getTokenContract(ADDRESSES.USDC);
            const weth = getTokenContract(ADDRESSES.WETH);
            const dex = getDexContract();
            
            const amt0 = ethers.utils.parseEther(amount0);
            const amt1 = ethers.utils.parseEther(amount1);
            
            // Approve both tokens
            alert('Step 1: Approving USDC...');
            await (await usdc.approve(ADDRESSES.SWAP_STAKE, amt0)).wait();
            
            alert('Step 2: Approving WETH...');
            await (await weth.approve(ADDRESSES.SWAP_STAKE, amt1)).wait();
            
            // Add liquidity
            alert('Step 3: Adding liquidity...');
            const tx = await dex.addLiquidity(amt0, amt1);
            await tx.wait();
            
            alert('Liquidity added! 🎉');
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
            <h2 style={{ marginBottom: '20px' }}>Add Liquidity</h2>
            
            <div style={{ marginBottom: '20px' }}>
                <label>USDC Amount</label>
                <input
                    type="number"
                    value={amount0}
                    onChange={(e) => setAmount0(e.target.value)}
                    placeholder="0.0"
                    style={inputStyle}
                />
            </div>
            
            <div style={{ marginBottom: '20px' }}>
                <label>WETH Amount</label>
                <input
                    type="number"
                    value={amount1}
                    onChange={(e) => setAmount1(e.target.value)}
                    placeholder="0.0"
                    style={inputStyle}
                />
            </div>
            
            <button
                onClick={handleAddLiquidity}
                disabled={!account || loading || !amount0 || !amount1}
                style={{
                    width: '100%',
                    padding: '15px',
                    background: loading ? '#666' : '#00d4ff',
                    color: '#1a1a2e',
                    border: 'none',
                    borderRadius: '8px',
                    fontSize: '18px',
                    fontWeight: 'bold',
                    cursor: loading ? 'not-allowed' : 'pointer'
                }}
            >
                {loading ? 'Processing...' : 'Add Liquidity'}
            </button>
        </div>
    );
}

export default Liquidity;