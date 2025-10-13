import { useEffect, useState } from "react";
import { ethers } from "ethers";
import { FUND_ME_CONTRACT_ADDRESS, FUND_ME_ABI } from "./utils";
import "./App.css";

function App() {
  const [metaMaskInstalled, setMetaMaskInstalled] = useState(false);

  useEffect(() => {
    if (window.ethereum) {
      setMetaMaskInstalled(true);
    }
  }, []);

  return (
    <>
      <h1>Intract with MetaMask</h1>
      <div className="card">
        {!metaMaskInstalled ? (
          <div>Please install MetaMask extension</div>
        ) : (
          <InteractWithEthereum />
        )}
      </div>
    </>
  );
}

function InteractWithEthereum() {
  const [connected, setIsConnected] = useState(false);
  const [userAddress, setUserAddress] = useState<string>("");
  const [userBalance, setUserBalance] = useState<ethers.utils.BigNumber>();
  const [fundMeBalance, setFundMeBalance] = useState<ethers.utils.BigNumber>();
  const [amoutToFund, setAmoutToFund] = useState<number>(0.1);

  const handleConnect = async () => {
    try {
      await window.ethereum?.request({
        method: "eth_requestAccounts",
      });

      // get user account
      const results = await window.ethereum?.request({
        method: "eth_accounts",
      });
      const userAddress = (results as string[])?.[0];
      const userBalance = await getBalance(userAddress);
      const fundMeBalance = await getFundMeBalance();
      console.log("🚀 ~ handleConnect ~ result:", results);
      setIsConnected(true);
      setUserAddress(userAddress);
      setUserBalance(userBalance);
      setFundMeBalance(fundMeBalance);
    } catch (error) {
      if (error.code === 4001) {
        // EIP-1193 userRejectedRequest error.
        // If this happens, the user rejected the connection request.
        console.log("Please connect to MetaMask.");
      } else {
        console.log(error);
      }
    }
  };

  const getBalance = async (
    userAddress: string
  ): Promise<ethers.utils.BigNumber | undefined> => {
    try {
      const provider = new ethers.providers.Web3Provider(window.ethereum!);
      const balance = await provider.getBalance(userAddress);
      return balance;
    } catch (error) {
      console.log(error);
    }
  };

  const getFundMeBalance = async () => {
    try {
      const provider = new ethers.providers.Web3Provider(window.ethereum!);
      const balance = provider.getBalance(FUND_ME_CONTRACT_ADDRESS);
      return balance;
    } catch (error) {
      console.log(error);
    }
  };

  const fundMeHandler = async () => {
    try {
      console.log(`Funding with ${amoutToFund} ether`);
      const provider = new ethers.providers.Web3Provider(window.ethereum!);
      const signer = provider.getSigner();
      const contract = new ethers.Contract(
        FUND_ME_CONTRACT_ADDRESS,
        FUND_ME_ABI,
        signer
      );
      const transactionResponse = await contract.fund({
        value: ethers.utils.parseEther(amoutToFund.toString()),
      });
      await transactionResponse.wait(1);
      refreshBalances();
    } catch (error) {
      console.log(error);
    }
  };

  const refreshBalances = async () => {
    try {
      const userBalance = await getBalance(userAddress);
      const fundMeBalance = await getFundMeBalance();
      setUserBalance(userBalance);
      setFundMeBalance(fundMeBalance);
    } catch (error) {
      console.log(error);
    }
  };

  const withdrawHandler = async () => {
    try {
      console.log("Withdrawing funds from fundme contract");
      const provider = new ethers.providers.Web3Provider(window.ethereum!);
      const signer = provider.getSigner();
      const contract = new ethers.Contract(
        FUND_ME_CONTRACT_ADDRESS,
        FUND_ME_ABI,
        signer
      );
      const transactionResponse = await contract.withdraw();
      await transactionResponse.wait(1);
      refreshBalances();
    } catch (error) {
      console.log(error);
    }
  };

  return (
    <div>
      {connected ? (
        <div>
          <div
            style={{
              marginBottom: "20px",
            }}
          >
            <button onClick={refreshBalances}>Refresh balances</button>
          </div>
          <div>
            {/* Account address and balance */}
            <span>
              USER = {userAddress} - (
              {ethers.utils.formatEther(userBalance ?? 0)} ETH)
            </span>
          </div>
          <div>
            {/* FundMe address and balance */}
            <span>
              FundMe = {FUND_ME_CONTRACT_ADDRESS} - (
              {ethers.utils.formatEther(fundMeBalance ?? 0)} ETH)
            </span>
          </div>
          <div
            style={{
              display: "flex",
              gap: "10px",
              justifyContent: "center",
              alignItems: "center",
              marginTop: "20px",
              marginBottom: "20px",
            }}
          >
            {/* fund me button */}
            <input
              type="number"
              value={amoutToFund}
              onChange={(e) => setAmoutToFund(Number(e.target.value))}
              placeholder="Amount to fund (in ether)"
            />
            <button onClick={fundMeHandler}>Fund me</button>
          </div>
          {/* // NOTE: will only works when we are connected with the contract owner */}
          {/* withdraw button */}
          <button onClick={withdrawHandler}>Withdraw</button>
        </div>
      ) : (
        <button onClick={handleConnect}>Connect your wallet</button>
      )}
    </div>
  );
}

export default App;
