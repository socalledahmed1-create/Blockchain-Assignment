# Assignment 21 — Custom Cross-Chain Bridge

**Student:** Ahmed Raza

## Task

Chainlink ke baghair apna testnet bridge banao. Source chain par tokens burn karo, authorized backend relayer confirmed transfer ko relay kare, aur destination chain par utne hi tokens mint hon. Transfer IDs track karo taake har transfer sirf ek dafa process ho.

## Concept asaan alfaaz mein

Assignment 20 mein message pahunchanay ka kaam Chainlink karta tha. Yahan wohi kaam tumhara apna **backend relayer** karta hai — ek program jo source chain ke events sunta rehta hai. Flow ye hai: user source bridge par `burnForBridge` call karta hai, tokens burn ho jate hain aur ek unique **transfer ID** ke saath event nikalta hai. Relayer ye event parhta hai, confirmation ka intezar karta hai, phir destination bridge par `mintFromBridge` call kar ke recipient ko utne hi tokens mint kar deta hai. Do hifazati rules hain: sirf **authorized relayer** mint kar sakta hai, aur har transfer ID sirf **ek dafa** process hota hai — dobara wahi ID aaye to revert (replay protection), taake ek burn se do mint na ho jayein. Is design mein bharosa relayer par hai, is liye asal systems mein relayer ki key ki hifazat sab se ahem hoti hai.

## Files

- `src/CustomBridge.sol` — `BridgeToken` (ABT), `SourceBridge` (burn + transfer ID + event), `DestinationBridge` (sirf relayer mint kare, replay protection)
- `test/CustomBridge.t.sol` — 6 tests
- `script/DeployCustomBridge.s.sol` — dono sides deploy, tumhara address relayer banta hai

## Local build aur tests

1. Is assignment ka folder khud VS Code mein kholo.
2. Ubuntu (WSL) terminal mein is folder mein jao.
3. Ye chalao:

```bash
forge build
forge test -vv
```

Result: **6 tests passed, 0 failed** — source par 30 ABT burn aur transfer ID record, relayer destination par utne hi 30 mint karta hai, har transfer ka ID alag hota hai, wahi ID dobara process karne par revert (replay), ghair-authorized address mint nahi kar sakta, aur zero amount burn par revert. Dono chains tests mein local simulate hoti hain (source aur destination ke alag token+bridge contracts).

## Sepolia par deploy

1. `.env.example` ki copy `.env` banao aur apni values daalo: RPC URL, apna public Sepolia address, aur sirf testnet wali private key.
2. Terminal mein ye chalao:

```bash
sed -i 's/\r$//' .env
source .env
cast wallet address --private-key $OWNER_1_PRIVATE_KEY
```

Address tumharay MetaMask Sepolia address se match hona chahiye.

3. Deploy karo (tumhara address hi authorized relayer banta hai):

```bash
forge script script/DeployCustomBridge.s.sol --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY --broadcast
```

**Warning:** Private key kabhi kisi ko mat bhejo, screenshot mat lo, aur GitHub par upload mat karo. `.env` is folder ki `.gitignore` mein hai, phir bhi ZIP ya folder share karne se pehle check kar lo ke `.env` andar na ho.

## Sepolia par khud kar ke dekho

1. Deploy ke baad addresses `.env` mein daalo (`SOURCE_TOKEN_ADDRESS`, `SOURCE_BRIDGE_ADDRESS`, `DEST_BRIDGE_ADDRESS`, `DEST_TOKEN_ADDRESS`), phir `source .env` chalao.
2. Faucet se source tokens lo, source bridge ko approve karo, burn karo:

```bash
cast send $SOURCE_TOKEN_ADDRESS "faucet(uint256)" 100000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
cast send $SOURCE_TOKEN_ADDRESS "approve(address,uint256)" $SOURCE_BRIDGE_ADDRESS 100000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
cast send $SOURCE_BRIDGE_ADDRESS "burnForBridge(uint256,uint256,address)" 30000000000000000000 11155111 $OWNER_1 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
```

Transaction ke `BridgeTransferInitiated` event se **transfer ID** note karo.

3. Ab relayer ban kar (tum khud) destination par mint karo — wahi transfer ID, wahi amount:

```bash
cast send $DEST_BRIDGE_ADDRESS "mintFromBridge(bytes32,address,uint256)" $TRANSFER_ID $OWNER_1 30000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $OWNER_1_PRIVATE_KEY
cast call $DEST_TOKEN_ADDRESS "balanceOf(address)(uint256)" $OWNER_1 --rpc-url $SEPOLIA_RPC_URL
```

Balance 30 ABT aana chahiye. Wahi `mintFromBridge` dobara chalao ge to revert hoga — yehi replay protection hai.

Note: demo mein dono sides ek hi chain (Sepolia) par hain aur relayer ka kaam tum khud Cast se karte ho. Asal setup mein source aur destination alag networks par deploy honge aur ek backend program event sun kar khud `mintFromBridge` call karega.

## Evidence kya dikhana hai

- `forge build` successful aur `forge test -vv` mein 6 tests passed ka output.
- Sepolia par burn transaction aur uska transfer ID, phir destination par mint ke baad recipient ka balance 30 ABT.
- Wahi transfer ID dobara process karne par revert ka output (replay protection ka saboot).
