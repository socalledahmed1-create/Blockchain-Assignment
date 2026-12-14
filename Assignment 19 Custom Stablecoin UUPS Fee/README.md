# Assignment 19 — Custom Stablecoin: Minting Fee + UUPS Upgrade

**Student:** Ahmed Raza

## Task

Collateral-backed stablecoin banao jo har successful mint par flat $1 fee le aur woh fee treasury ko jaye. UUPS version mein pehle V1 deploy karo jahan minting bilkul free ho aur borrower position kholo. Phir engine ko V2 par upgrade kar ke fee shuru karo. Verify karo ke proxy address, collateral aur debt mehfooz rahe, aur agla mint treasury ko $1 bheje.

## Concept asaan alfaaz mein

Ye Assignment 18 (stablecoin) aur Assignment 16 (UUPS proxy) ka combination hai. Engine proxy ke peeche chalta hai: address aur data (collateral, debt) proxy ke paas, code implementation ka. **V1** mein minting free hai. **V2** sirf ek cheez badalta hai — har successful mint par flat **$1 (1 aUSD)** fee kat kar treasury ko jati hai, baqi user ko milta hai, lekin debt poori amount ka banta hai. Masalan V2 mein 100 aUSD mint karo to tumhein 99 milenge, treasury ko 1 jayega, debt 100 ka hoga. Upgrade ke baad bhi proxy address wohi rehta hai aur purani position (collateral + debt) bilkul mehfooz rehti hai, kyunke storage layout nahi badla.

## Files

- `src/CustomStablecoin.sol` — `MockCollateral`, `MockPriceFeed`, `AhmedUSD`, `StablecoinEngineV1` (fee-free) aur `StablecoinEngineV2` ($1 fee)
- `src/ERC1967Proxy.sol` — Assignment 16 wala chhota ERC-1967 proxy
- `test/CustomStablecoin.t.sol` — 6 tests
- `script/DeployCustomStablecoin.s.sol` — V1 + proxy deploy
- `script/UpgradeToV2.s.sol` — V2 deploy kar ke upgrade

## Local build aur tests

1. Is assignment ka folder khud VS Code mein kholo.
2. Ubuntu (WSL) terminal mein is folder mein jao.
3. Ye chalao:

```bash
forge build
forge test -vv
```

Result: **6 tests passed, 0 failed** — V1 mein minting fee-free (poori amount mili, treasury ko kuch nahi), upgrade ke baad proxy address/collateral/debt/balance sab mehfooz aur version 2, V2 mein 100 mint par treasury ko $1 aur user ko 99, non-owner upgrade fail, dobara initialize fail, aur hadd se zyada mint fail honay par fee bhi nahi katti.

## Sepolia par deploy

1. `.env.example` ki copy `.env` banao aur apni values daalo: RPC URL, apna public Sepolia address, aur sirf testnet wali private key.
2. Terminal mein ye chalao:

```bash
sed -i 's/\r$//' .env
source .env
cast wallet address --private-key $OWNER_1_PRIVATE_KEY
```

Address tumharay MetaMask Sepolia address se match hona chahiye.

3. Deploy karo (treasury filhal tumhara apna address banta hai):

```bash
forge script script/DeployCustomStablecoin.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY --broadcast
```

**Warning:** Private key kabhi kisi ko mat bhejo, screenshot mat lo, aur GitHub par upload mat karo. `.env` is folder ki `.gitignore` mein hai, phir bhi ZIP ya folder share karne se pehle check kar lo ke `.env` andar na ho.

## Sepolia par khud kar ke dekho

1. Deploy ke baad proxy aur collateral ke addresses `.env` mein daalo (`PROXY_ADDRESS`, `COLLATERAL_ADDRESS`), phir `source .env` chalao. Proxy hi tumhara permanent engine address hai.
2. V1 mein position kholo — faucet, approve, deposit, mint:

```bash
cast send $COLLATERAL_ADDRESS "faucet(uint256)" 10000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
cast send $COLLATERAL_ADDRESS "approve(address,uint256)" $PROXY_ADDRESS 10000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
cast send $PROXY_ADDRESS "depositCollateral(uint256)" 10000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
cast send $PROXY_ADDRESS "mintStablecoin(uint256)" 5000000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
cast call $PROXY_ADDRESS "version()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast call $PROXY_ADDRESS "debtMinted(address)(uint256)" $OWNER_1 --rpc-url $SEPOLIA_RPC_URL
```

Version 1 aur debt 5000 aUSD aana chahiye, fee koi nahi kati hogi.

3. V2 par upgrade karo aur usi proxy address par check karo:

```bash
forge script script/UpgradeToV2.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY --broadcast
cast call $PROXY_ADDRESS "version()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast call $PROXY_ADDRESS "mintingFee()(uint256)" --rpc-url $SEPOLIA_RPC_URL
cast call $PROXY_ADDRESS "debtMinted(address)(uint256)" $OWNER_1 --rpc-url $SEPOLIA_RPC_URL
```

Version 2, fee `1000000000000000000` ($1), aur debt ab bhi 5000 — position mehfooz hai.

4. Ab 100 aUSD aur mint karo; tumhein 99 milenge aur $1 treasury (tumharay apne address, kyunke deploy mein treasury tum hi ho) ko jayega. Debt 5100 ho jayega:

```bash
cast send $PROXY_ADDRESS "mintStablecoin(uint256)" 100000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
cast call $PROXY_ADDRESS "debtMinted(address)(uint256)" $OWNER_1 --rpc-url $SEPOLIA_RPC_URL
```

## Evidence kya dikhana hai

- `forge build` successful aur `forge test -vv` mein 6 tests passed ka output.
- Sepolia par proxy address, V1 mein version 1 + debt 5000, upgrade ke baad usi address par version 2 + fee $1 + debt ab bhi 5000.
- V2 mint ke baad debt 5100 aur treasury ko $1 janay ka saboot (test output ya balance check).
