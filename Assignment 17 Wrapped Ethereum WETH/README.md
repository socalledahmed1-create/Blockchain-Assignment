# Assignment 17 — Wrapped Ethereum (WETH)

**Course:** Blockchain & Smart Contract Development
**Student:** Ahmed Raza
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Ek wrapper banao jo har deposit kiye gaye ETH ke badle 1 WETH mint kare. Balance ka hissa unwrap karo: WETH burn ho aur utna hi ETH wapas mil jaye.

## Concept asaan alfaaz mein

ETH khud ERC-20 token nahi hai, is liye bohat se contracts (DEX, lending waghera) usay seedha istemal nahi kar sakte. **WETH** is maslay ka hal hai: tum ETH contract mein lock karte ho aur badle mein bilkul barabar ka ERC-20 token le lete ho — 1 ETH = 1 WETH, hamesha. Jab chaho WETH burn kar ke apna ETH wapas nikaal lo. Contract ke paas jitna ETH lock hai, total WETH supply bhi utni hi hoti hai, is liye har WETH ke peeche asal ETH mojood hai.

## Files

- `src/WETH.sol` — WETH contract: `deposit`, `withdraw`, `receive` (seedha ETH bhejne par deposit), aur ERC-20 `transfer`/`approve`/`transferFrom`
- `test/WETH.t.sol` — 6 tests
- `script/DeployWETH.s.sol` — Sepolia deployment

## Local build aur tests

```bash
forge build
forge test -vv