import { useState } from 'react';
import Navbar from './components/Navbar';
import Swap from './components/Swap';
import Liquidity from './components/Liquidity';
import Staking from './components/Staking';

function App() {
    // State to track which page we're on
    const [tab, setTab] = useState('swap');
    
    // State to track connected wallet
    const [account, setAccount] = useState(null);

    // Connect wallet function
    const connectWallet = async () => {
        if (window.ethereum) {
            try {
                const accounts = await window.ethereum.request({ 
                    method: 'eth_requestAccounts' 
                });
                setAccount(accounts[0]);
            } catch (error) {
                alert('Please connect your wallet');
            }
        } else {
            alert('Please install MetaMask!');
        }
    };

    return (
        <div style={{ 
            minHeight: '100vh', 
            background: '#1a1a2e', 
            color: 'white',
            fontFamily: 'Arial, sans-serif'
        }}>
            <Navbar 
                tab={tab} 
                setTab={setTab} 
                account={account} 
                connectWallet={connectWallet} 
            />
            
            <div style={{ 
                maxWidth: '500px', 
                margin: '50px auto', 
                padding: '20px'
            }}>
                {/* Show different page based on tab */}
                {tab === 'swap' && <Swap account={account} />}
                {tab === 'liquidity' && <Liquidity account={account} />}
                {tab === 'staking' && <Staking account={account} />}
            </div>
        </div>
    );
}

export default App;