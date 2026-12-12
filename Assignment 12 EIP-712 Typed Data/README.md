# Assignment 12: EIP-712 Typed Data

**Course:** Blockchain & Smart Contract Development
**Student:** Ahmed Raza
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Ek **payment message** define karo jis mein recipient aur amount hon. Usay **EIP-712** ke tareeqay se sign karo, jahan domain chain aur verifying contract ko identify kare. Phir contract mein **on-chain verify** karo.

## Concept aasan alfaaz mein

Assignment 11 mein hum ne plain text sign kiya tha. Masla ye hai ke plain text sign karte waqt user ko saaf nazar nahi aata ke wo kis cheez ki ijazat de raha hai.

**EIP-712** is ka hal hai: data ek saaf structure mein hota hai, jaise:

```text
Payment
  recipient: 0x...
  amount: 5000000000000000000
  nonce: 1
  deadline: 1893456000