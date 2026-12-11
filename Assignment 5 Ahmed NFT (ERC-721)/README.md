# Assignment 5: ERC-721 NFT

**Course:** Blockchain & Smart Contract Development  
**Student:** Ahmed Raza  
**Tool:** Foundry

## Task

Mint two NFTs with distinct token IDs. Transfer one to another wallet and use `ownerOf` to show who owns each token afterward.

## Contract: AhmedNFT

`src/AhmedNFT.sol` ek ERC-721 NFT contract hai:

- **Name:** Ahmed NFT
- **Symbol:** ANFT

ERC-20 se farq: ERC-20 mein har token ek jaisa hota hai, jaise rupay ka note. NFT mein har token unique hota hai, jaise ghar ki registry — har ek ki apni token ID aur apna malik hota hai.

## Ahem Functions

- `mint(to, uri)` — naya NFT banata hai. Har mint par agli token ID milti hai: 1, 2, 3... URI har NFT ki alag pehchan rakhta hai.
- `ownerOf(tokenId)` — batata hai is token ka malik kaun hai. Agar token maujood na ho to revert hota hai.
- `balanceOf(address)` — batata hai wallet mein kul kitnay NFT hain.
- `tokenURI(tokenId)` — token ki URI wapas deta hai.
- `approve(approved, tokenId)` — malik kisi address ko is token ko transfer karne ki ijazat deta hai.
- `getApproved(tokenId)` — batata hai kisay ijazat mili hui hai.
- `transferFrom(from, to, tokenId)` — NFT ek wallet se dusray wallet mein bhejta hai. Sirf malik ya approved address ye kar sakta hai. Transfer ke baad approval khatam ho jati hai.

Har mint aur transfer par `Transfer` event emit hota hai. Mint mein `from` zero address hota hai, kyunkay token pehle maujood nahi tha.

## Task ki Misaal

1. Alice ko token ID 1 mint hota hai, URI `ipfs://ahmed-nft-1`.
2. Alice ko token ID 2 mint hota hai, URI `ipfs://ahmed-nft-2`.
3. Alice token ID 1 Bob ko transfer karti hai.
4. Ab `ownerOf(1)` Bob hai, aur `ownerOf(2)` Alice hai.
5. `balanceOf(Alice)` 1 hai, aur `balanceOf(Bob)` bhi 1 hai.

## Project Structure

```text
Assignment 5/
├── foundry.toml
├── src/
│   └── AhmedNFT.sol
├── test/
│   └── AhmedNFT.t.sol
└── script/
    └── DeployAhmedNFT.s.sol
```

## Commands

Contract compile karne ke liye:

```bash
forge build
```

Tests chalanay ke liye:

```bash
forge test -vv
```

## Test Result

5 tests likhe gaye aur saaray passed hain:

- `testMintTwoNftsWithDistinctIds` — do NFT alag token IDs (1 aur 2) ke saath mint hotay hain, dono ka malik Alice hai.
- `testTransferOneNftAndCheckOwners` — ek NFT Bob ko transfer hota hai, `ownerOf` se dono ke malik confirm hotay hain.
- `testNonOwnerCannotTransfer` — ghair-malik NFT transfer nahi kar sakta.
- `testApproveAndTransfer` — approve ke baad approved address transfer kar sakta hai, aur approval khatam ho jati hai.
- `testOwnerOfNonExistentTokenReverts` — na-maujood token ka `ownerOf` revert hota hai.

```text
5 passed; 0 failed
```
