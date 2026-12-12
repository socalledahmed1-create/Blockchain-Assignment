# Assignment 10: Multisignature Wallet

**Course:** Blockchain & Smart Contract Development
**Student:** Ahmed Raza
**Tool:** Foundry (Forge, Cast), Sepolia testnet, MetaMask

## Task

Ek multisignature wallet banao jis ke **3 owners** hon aur kisi bhi payment ke liye **2 alag owners ki approvals** lazmi hon. Dikhao ke ek approval kaafi nahi hoti, aur jo payment execute ho jaye wo dobara execute nahi hoti.

## Concept aasan alfaaz mein

Aam wallet mein ek private key hoti hai — jis ke paas key hai, wo paisay nikaal sakta hai. Multisig wallet mein paisay contract ke paas hote hain aur payment tabhi nikalti hai jab tay shuda tadaad mein owners approve karein. Yahan 3 owners mein se 2 ki approval chahiye, isay **2-of-3 multisig** kehte hain.

Flow ye hai:

1. Ek owner `submitTransaction` se payment propose karta hai. Us ki apni approval gin li jati hai, yani abhi sirf **1 approval** hai.
2. Agar is waqt `executeTransaction` chalaya jaye to transaction **revert** ho jati hai, kyunkay 2 approvals chahiyein.
3. Dusra owner `confirmTransaction` se apni approval deta hai. Ek hi owner do dafa approval nahi de sakta, is liye approvals hamesha **alag alag** owners ki hoti hain.
4. Ab koi bhi owner `executeTransaction` chala sakta hai aur payment recipient ko chali jati hai.
5. Wahi payment dobara execute karne ki koshish revert ho jati hai — payment **sirf ek dafa** jati hai.

## Files

```text
Assignment 10 Multisignature Wallet/
├── foundry.toml
├── src/
│   └── MultiSigWallet.sol
├── test/
│   └── MultiSigWallet.t.sol
├── script/
│   └── DeployMultiSigWallet.s.sol
├── .env.example
└── README.md