import { useState } from 'react';
import { ethers } from 'ethers';
import { ADDRESSES, getDexContract, getTokenContract } from '../utils/contracts';

function Swap({ account }) {
    const [amountIn, setAmountIn] = useState('');
    const [amountOut, setAmountOut] = useState('');
    const [loading, setLoading] = useState(false);

    // Style for inputs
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

    // Preview how much you'll get
    const previewPrice = async () => {
        if (!amountIn || !account) return;
        
        try {
            const dex = getDexContract();
            const amount = ethers.utils.parseEther(amountIn);
            const price = await dex.getPrice(ADDRESSES.USDC, amount);
            setAmountOut(ethers.utils.formatEther(price));
        } catch (error) {
            console.log('Preview failed');
        }
    };

    // Execute swap
    const handleSwap = async () => {
        if (!amountIn || !account) {
            alert('Connect wallet and enter amount');
            return;
        }
        
        try {
            setLoading(true);
            
            // 1. Get contracts
            const usdc = getTokenContract(ADDRESSES.USDC);
            const dex = getDexContract();
            
            // 2. Convert amount to wei (18 decimals)
            const amount = ethers.utils.parseEther(amountIn);
            
            // 3. Approve USDC spending
            alert('Step 1: Approving USDC...');
            const approveTx = await usdc.approve(ADDRESSES.SWAP_STAKE, amount);
            await approveTx.wait();
            
            // 4. Get price and calculate minimum output (5% slippage)
            const price = await dex.getPrice(ADDRESSES.USDC, amount);
            const minOut = price.mul(95).div(100);
            
            // 5. Execute swap
            alert('Step 2: Swapping...');
            const swapTx = await dex.swap(ADDRESSES.USDC, amount, minOut);
            await swapTx.wait();
            
            alert('Swap successful! 🎉');
            setAmountIn('');
            setAmountOut('');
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
            <h2 style={{ marginBottom: '20px' }}>Swap Tokens</h2>
            
            {/* Input */}
            <div style={{ marginBottom: '20px' }}>
                <label>You Pay (USDC)</label>
                <input
                    type="number"
                    value={amountIn}
                    onChange={(e) => {
                        setAmountIn(e.target.value);
                        previewPrice();
                    }}
                    placeholder="0.0"
                    style={inputStyle}
                />
            </div>
            
            {/* Output */}
            <div style={{ marginBottom: '20px' }}>
                <label>You Receive (WETH)</label>
                <input
                    type="text"
                    value={amountOut}
                    disabled
                    placeholder="0.0"
                    style={{...inputStyle, color: '#888'}}
                />
            </div>
            
            {/* Swap button */}
            <button
                onClick={handleSwap}
                disabled={!account || loading || !amountIn}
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
                {loading ? 'Processing...' : 'Swap'}
            </button>
            
            <p style={{ color: '#888', marginTop: '15px', fontSize: '14px' }}>
                Fee: 0.3% | Slippage: 5%
            </p>
        </div>
    );
}

export default Swap;