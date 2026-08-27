function Navbar({ tab, setTab, account, connectWallet }) {
    // Simple button style
    const buttonStyle = {
        padding: '10px 20px',
        margin: '0 5px',
        border: 'none',
        borderRadius: '8px',
        cursor: 'pointer',
        fontSize: '16px'
    };

    return (
        <div style={{
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            padding: '20px',
            borderBottom: '1px solid #333'
        }}>
            {/* Logo */}
            <div style={{ fontSize: '24px', fontWeight: 'bold', color: '#00d4ff' }}>
                SwapStake
            </div>

            {/* Navigation buttons */}
            <div>
                <button 
                    onClick={() => setTab('swap')}
                    style={{
                        ...buttonStyle,
                        background: tab === 'swap' ? '#00d4ff' : 'transparent',
                        color: tab === 'swap' ? '#1a1a2e' : 'white'
                    }}
                >
                    Swap
                </button>
                
                <button 
                    onClick={() => setTab('liquidity')}
                    style={{
                        ...buttonStyle,
                        background: tab === 'liquidity' ? '#00d4ff' : 'transparent',
                        color: tab === 'liquidity' ? '#1a1a2e' : 'white'
                    }}
                >
                    Liquidity
                </button>
                
                <button 
                    onClick={() => setTab('staking')}
                    style={{
                        ...buttonStyle,
                        background: tab === 'staking' ? '#00d4ff' : 'transparent',
                        color: tab === 'staking' ? '#1a1a2e' : 'white'
                    }}
                >
                    Staking
                </button>
            </div>

            {/* Wallet connection button */}
            <button
                onClick={connectWallet}
                style={{
                    padding: '10px 20px',
                    background: account ? '#4caf50' : '#ff6b6b',
                    color: 'white',
                    border: 'none',
                    borderRadius: '8px',
                    cursor: 'pointer'
                }}
            >
                {account 
                    ? `${account.slice(0, 6)}...${account.slice(-4)}` 
                    : 'Connect Wallet'
                }
            </button>
        </div>
    );
}

export default Navbar;