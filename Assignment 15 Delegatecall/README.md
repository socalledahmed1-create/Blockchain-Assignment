# Assignment 15 — Delegatecall

**Course:** Blockchain & Smart Contract Development
**Student:** Ahmed Raza
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Contract A contract B ka code matching storage layouts ke saath `delegatecall` se chalaye. Dono contracts ki stored values compare hon, aur record ho ke delegated code ko `msg.sender` kaun nazar aata hai.

## Concept asaan alfaaz mein

`call()` mein B ka code B ki storage par chalta hai. `delegatecall` mein B ka **code** chalta hai lekin **storage A ki** istemal hoti hai, aur `msg.sender` bhi asal bulane wala rehta hai, A nahi. Yehi proxy contracts ki buniyad hai. Khatra ye hai ke agar dono ka storage layout match na kare to ghalat slot par data likha jayega — is liye yahan dono mein slot 0 par `value` aur slot 1 par `lastSender` rakha gaya hai.

## Files

- `src/DelegatecallDemo.sol` — `Logic` (contract B) aur `ProxyA` (contract A)
- `test/DelegatecallDemo.t.sol` — 5 tests
- `script/DeployDelegatecallDemo.s.sol` — Sepolia deployment

## Local build aur tests

```bash
forge build
forge test -vv