# Assignment 4: ERC-20 Token

**Course:** Blockchain & Smart Contract Development  
**Student:** Ahmed Raza  
**Tool:** Foundry

## Task

Create a fungible ERC-20 token, transfer it between wallets, and use `approve` and `transferFrom` to allow limited spending by another address.

## Contract: AhmedToken

`src/AhmedToken.sol` ek ERC-20 token hai:

- **Name:** Ahmed Token
- **Symbol:** AHD
- **Decimals:** 18
- **Initial supply:** 1000 AHD, jo deploy karne walay wallet ko miltay hain.

Fungible ka matlab hai har token ek jaisa hai — ek AHD dusray AHD ke barabar hai, bilkul rupay ke note ki tarah.

## Ahem Functions

- `balanceOf(address)` — kisi wallet ka token balance parhta hai.
- `transfer(to, amount)` — apnay token dusray wallet ko bhejta hai. Balance kam ho ya address zero ho to transaction revert ho jati hai.
- `approve(spender, amount)` — kisi address ko ijazat deta hai ke wo tumhare itnay token kharch kar sakay. Is ijazat ko allowance kehte hain.
- `allowance(owner, spender)` — parhta hai ke spender ko kitni ijazat baqi hai.
- `transferFrom(from, to, amount)` — spender allowance istemal kar ke owner ke token bhejta hai. Har kharch par allowance kam ho jati hai, is liye spender ijazat se zyada nahi kharch kar sakta.

Har transfer par `Transfer` event aur har approve par `Approval` event emit hota hai, taake wallets aur explorers token ki harkat track kar sakain.

## Approve + TransferFrom ki Misaal

1. Ahmed `approve(spender, 50 AHD)` karta hai.
2. Spender `transferFrom(Ahmed, Bob, 30 AHD)` karta hai.
3. Bob ko 30 AHD mil jate hain, aur allowance 50 se kam ho kar 20 AHD reh jati hai.
4. Agar spender 20 AHD se zyada kharch karne ki koshish kare, transaction revert ho jayegi.

Yehi tareeqa DEX aur marketplace contracts istemal karte hain: pehle user approve karta hai, phir contract mehdood raqam kharch karta hai.

## Project Structure

```text
Assignment 4/
├── foundry.toml
├── src/
│   └── AhmedToken.sol
├── test/
│   └── AhmedToken.t.sol
└── script/
    └── DeployAhmedToken.s.sol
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

- `testInitialSupply` — total supply 1000 AHD hai aur saaray token deployer ke paas hain.
- `testTransfer` — token ek wallet se dusray wallet mein transfer hotay hain.
- `testTransferMoreThanBalanceReverts` — balance se zyada transfer fail hota hai.
- `testApproveAndTransferFrom` — approve ke baad spender mehdood raqam kharch karta hai aur allowance kam ho jati hai.
- `testTransferFromMoreThanAllowanceReverts` — allowance se zyada kharcha fail hota hai.

```text
5 passed; 0 failed
```
