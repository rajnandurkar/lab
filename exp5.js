// create a directory and cd into it
// npm init -y
// npm install web3@1.10.0
// npm install -g truffle
// npx install -g ganache-cli
//the start in terminal 1 :> ganache-cli
//the start in terminal 2 :> node transfer.js
const Web3 = require("web3");

const web3 = new Web3("http://127.0.0.1:8545"); // ganache-cli default endpoint

async function main() {
    const accounts = await web3.eth.getAccounts();

    console.log("Sender:", accounts[0]);
    console.log("Receiver:", accounts[1]);

    const tx = await web3.eth.sendTransaction({
        from: accounts[0],
        to: accounts[1],
        value: web3.utils.toWei("1", "ether") // sending 1 ETH
    });

    console.log("Transaction Hash:", tx.transactionHash);

    const bal0 = await web3.eth.getBalance(accounts[0]);
    const bal1 = await web3.eth.getBalance(accounts[1]);

    console.log("Updated Balances:");
    console.log("Account 0:", web3.utils.fromWei(bal0, "ether"), "ETH");
    console.log("Account 1:", web3.utils.fromWei(bal1, "ether"), "ETH");
}

main();
