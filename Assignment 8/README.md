# Assignment 8: Foundry Development, Testing and Deployment

**Course:** Blockchain & Smart Contract Development  
**Student:** Ahmed Raza  
**Tool:** Foundry (Forge, Anvil, Cast)

## Task

Use Foundry to build a contract, test a successful call and a reverting call, deploy locally with Anvil, read state with Cast, and run the deployment script on a testnet.

## Contract: FoundryDemo

`src/FoundryDemo.sol` ek chhota contract hai:

- `owner` — deploy karne wala address.
- `myNumber` — stored value.
- `setNumber(uint256)` — sirf owner number badal sakta hai, aur `NumberUpdated` event emit hota hai.
- `getNumber()` — stored number parhta hai.

Contract chhota rakha gaya hai kyunkay is assignment ka asal kaam Foundry ka poora tareeqa hai: build, test, local deploy, Cast, aur testnet deployment.

## 1. Forge Build

```bash
forge build --force
```

Result: `Compiler run successful!`

## 2. Forge Test

```bash
forge test -vv
```

3 tests passed hain:

- `testOwnerIsDeployer` — owner deployer hai aur shuru mein number 0 hai.
- `testSuccessfulCall` — owner `setNumber(42)` karta hai, number badal jata hai aur event emit hota hai. Ye successful call hai.
- `testRevertingCall` — ghair-owner `setNumber(42)` karta hai aur transaction revert ho jati hai. Ye reverting call hai.

```text
3 passed; 0 failed
```

## 3. Anvil Par Local Deploy

Anvil local test blockchain hai jo apnay computer par chalti hai:

```bash
anvil
```

Dusray terminal mein deployment script chalayi gayi:

```bash
forge script script/DeployFoundryDemo.s.sol --rpc-url http://127.0.0.1:8545 --private-key <anvil-test-key> --broadcast
```

Result:

- Chain: Anvil local, chain ID 31337
- Contract address: `0x5FbDB2315678afecb367f032d93F642f64180aa3`
- `ONCHAIN EXECUTION COMPLETE & SUCCESSFUL`

Anvil ki private key sab ko maloom test key hai aur sirf local kaam ke liye hai.

## 4. Cast Se State Parhna

Pehle number parha gaya:

```bash
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "getNumber()(uint256)" --rpc-url http://127.0.0.1:8545
```

Result: `0`

Phir number set kiya gaya:

```bash
cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "setNumber(uint256)" 42 --rpc-url http://127.0.0.1:8545 --private-key <anvil-test-key>
```

Transaction kamyab hui: status 1, block 2, transaction hash `0x91f9e41811c9bfeba476331714a22970ef38bc89f040aaf9cc62532ddfc8b794`.

Dobara parhne par result `42` aaya.

`cast call` sirf state parhta hai, gas nahi lagti. `cast send` transaction bhejta hai, is liye private key aur gas chahiye hoti hai.

## 5. Sepolia Testnet Par Deployment

Wahi deployment script Sepolia testnet par chalayi gayi. RPC URL, account address aur testnet private key local `.env` file se load kiye gaye. `.env` file `.gitignore` mein hai aur GitHub par upload nahi hoti.

```bash
source .env
forge script script/DeployFoundryDemo.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast
```

Result:

- Chain: Sepolia, chain ID 11155111
- Contract address: `0x9ed4fBF9D3161c022d452a46Bd2d0c158213f597`
- Block: 12317022
- `ONCHAIN EXECUTION COMPLETE & SUCCESSFUL`

Sepolia par Cast se check:

```bash
cast call 0x9ed4fBF9D3161c022d452a46Bd2d0c158213f597 "getNumber()(uint256)" --rpc-url $SEPOLIA_RPC_URL
```

Result: `0`, kyunkay ye naya deployed contract hai.

## Project Structure

```text
Assignment 8/
├── foundry.toml
├── src/
│   └── FoundryDemo.sol
├── test/
│   └── FoundryDemo.t.sol
└── script/
    └── DeployFoundryDemo.s.sol
```

## Ahem Baatein

- Private key ya seed phrase kabhi chat, screenshot ya GitHub par share nahi karni chahiye.
- `.env` file `.gitignore` mein honi chahiye taake galti se upload na ho.
- Anvil ki test key sirf local kaam ke liye hai, testnet ya mainnet par istemal nahi karni chahiye.
- Testnet par bhi sirf testnet wala alag account istemal karna chahiye.
