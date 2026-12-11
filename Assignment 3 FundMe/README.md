# Assignment 3: Fund Me Contract

**Course:** Blockchain & Smart Contract Development  
**Student:** Ahmed Raza  
**Tool:** Foundry

## Task

Build a Fund Me contract that accepts ETH contributions, records how much each address contributed, and lets only the owner withdraw the funds.

## Contract: FundMe

`src/FundMe.sol` ek donation box ki tarah hai: koi bhi ETH daal sakta hai, lekin paisay sirf owner nikaal sakta hai.

- `owner` — contract deploy karne wala address. Constructor mein `owner = msg.sender` se set hota hai.
- `contributions` — mapping jo har address ki di hui raqam record karti hai.
- `contributors` — un addresses ki list jinhon ne fund kiya.
- `fund()` — `payable` function hai. ETH receive karta hai, `msg.value` ko sender ke record mein jama karta hai, aur `Funded` event emit karta hai. Agar ETH 0 ho to transaction revert ho jati hai.
- `withdraw()` — sirf owner call kar sakta hai (`onlyOwner` modifier). Saara balance owner ko bhejta hai, sab contributions 0 kar deta hai, aur `Withdrawn` event emit karta hai.
- `getContribution(address)` — kisi address ki contribution parhta hai. Ye state parhna hai, is par gas nahi lagti.
- `getBalance()` — contract ka balance parhta hai.
- `receive()` — agar koi seedha contract ko ETH bheje, to wo bhi `fund()` ki tarah record ho jata hai.

## Ahem Concepts

- **payable:** jo function ETH receive kar sakta hai, usay `payable` likhna parta hai.
- **msg.value:** transaction ke saath bheji gayi ETH ki raqam.
- **msg.sender:** function call karne walay ka address.
- **mapping:** register jaisa data structure, jahan har address ke saamnay us ki raqam likhi hoti hai.
- **modifier:** function se pehle lagne wali shart. `onlyOwner` check karta hai ke call karne wala owner hai ya nahi.
- **require:** agar shart poori na ho to transaction revert ho jati hai.
- **call:** ETH bhejne ka tareeqa. `withdraw` mein owner ko balance `call` se bheja jata hai, aur success check kiya jata hai.

## Project Structure

```text
Assignment 3/
├── foundry.toml
├── src/
│   └── FundMe.sol
├── test/
│   └── FundMe.t.sol
└── script/
    └── DeployFundMe.s.sol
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

- `testOwnerIsDeployer` — owner wahi hai jis ne contract deploy kiya.
- `testFundRecordsContribution` — fund karne par contribution aur balance record hota hai.
- `testFundWithZeroEthReverts` — 0 ETH bhejne par transaction revert hoti hai.
- `testOnlyOwnerCanWithdraw` — ghair-owner withdraw nahi kar sakta.
- `testOwnerCanWithdraw` — owner withdraw karta hai, contract khaali ho jata hai aur records reset ho jate hain.

```text
5 passed; 0 failed
```
