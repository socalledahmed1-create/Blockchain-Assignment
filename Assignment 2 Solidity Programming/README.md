# Assignment 2: Solidity Programming

**Course:** Blockchain & Smart Contract Development  
**Student:** Ahmed Raza  
**Tool:** Foundry

## Task

Write a contract that stores a value, lets a user update it, and emits an event when it changes. Use it to explain the difference between reading state and sending a transaction.

## Contract: SimpleStorage

`src/SimpleStorage.sol` mein ek contract hai jo ek number store karta hai:

- `myNumber` — stored value. Ye `public` hai, is liye isay bahir se parha ja sakta hai.
- `setNumber(uint256 _number)` — number ko nayi value se update karta hai.
- `getNumber()` — stored number wapas deta hai. Ye `view` function hai.
- `NumberUpdated` event — jab number change hota hai, ye event emit hota hai. Is mein user ka address, purana number aur naya number hota hai.

## Reading State vs Sending a Transaction

### Reading state (state parhna)

`getNumber()` aur `myNumber` ko parhna state parhna hai.

- Blockchain par koi cheez change nahi hoti.
- Koi transaction nahi banti.
- Gas nahi lagti, kyunkay node sirf apnay paas maujood data se jawab de deta hai.
- Jawab foran mil jata hai, block confirm honay ka intezaar nahi karna parta.

Misaal: notebook mein likha number sirf dekhna. Dekhne se notebook mein kuch change nahi hota.

### Sending a transaction (transaction bhejna)

`setNumber(7)` call karna transaction bhejna hai, kyunkay is se stored number change hota hai.

- Blockchain ki state change hoti hai, is liye transaction ko block mein shamil hona parta hai.
- Transaction par wallet se signature lagta hai.
- Gas lagti hai, kyunkay network ko ye change record karna parta hai.
- Event emit hota hai, jo blockchain ke log mein record ho jata hai.
- Transaction confirm honay mein waqt lagta hai.

Misaal: notebook mein purana number mita kar naya number likhna. Ab notebook change ho gayi hai, aur sab ko ye change record karna parega.

### Farq ek nazar mein

| Cheez | State parhna (`getNumber`) | Transaction bhejna (`setNumber`) |
|---|---|---|
| State change hoti hai? | Nahi | Haan |
| Gas lagti hai? | Nahi | Haan |
| Signature chahiye? | Nahi | Haan |
| Block mein shamil hona parta hai? | Nahi | Haan |
| Event emit hota hai? | Nahi | Haan, `NumberUpdated` |

## Project Structure

```text
Assignment 2/
├── foundry.toml
├── src/
│   └── SimpleStorage.sol
├── test/
│   └── SimpleStorage.t.sol
└── script/
    └── DeploySimpleStorage.s.sol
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

3 tests likhe gaye aur teeno passed hain:

- `testInitialNumberIsZero` — shuru mein number 0 hota hai.
- `testSetAndGetNumber` — number set kar ke wapas parha ja sakta hai.
- `testSetNumberEmitsEvent` — number change honay par `NumberUpdated` event emit hota hai.

```text
3 passed; 0 failed
```
