# Assignment 7: Factory Contract

**Course:** Blockchain & Smart Contract Development  
**Student:** Ahmed Raza  
**Tool:** Foundry

## Task

Deploy a new ERC-20 token, NFT collection, and marketplace in one transaction through a factory contract, and record the addresses for each creator.

## Contracts

Is assignment mein chaar contract hain:

- `src/AhmedToken.sol` — ERC-20 token (AHD).
- `src/AhmedNFT.sol` — ERC-721 NFT collection (ANFT).
- `src/NFTMarketplace.sol` — marketplace jahan 5 AHD mein NFT mint hota hai.
- `src/MarketplaceFactory.sol` — factory jo teenon contract ek saath deploy karti hai.

## Factory Kaise Kaam Karti Hai

- Creator `createMarketplace(initialSupply)` call karta hai.
- Factory pehle naya `AhmedToken` deploy karti hai. Token ki saari supply creator ko milti hai.
- Phir factory nayi `AhmedNFT` collection deploy karti hai.
- Phir factory naya `NFTMarketplace` deploy karti hai, jis ka owner creator hota hai.
- Teenon addresses creator ke naam par record ho jate hain, aur `MarketplaceCreated` event emit hota hai.
- Ye sab ek hi transaction mein hota hai.

Do tabdeeliyan khaas hain:

- Token ke constructor mein `recipient` hai, taake supply factory ke bajaye creator ko mile.
- Marketplace ke constructor mein `marketplaceOwner` hai, taake payment creator nikaal sakay, factory nahi.

## Record Parhna

- `getDeploymentCount(creator)` — batata hai creator ne kitni deployments banayi hain.
- `getDeployment(creator, index)` — us deployment ke token, NFT aur marketplace addresses deta hai.
- `totalDeployments` — factory se bani kul deployments.

Har creator ki deployments alag record hoti hain. Ek creator dusray creator ki deployment se alag token aur marketplace rakhta hai.

## Project Structure

```text
Assignment 7/
├── foundry.toml
├── src/
│   ├── AhmedToken.sol
│   ├── AhmedNFT.sol
│   ├── NFTMarketplace.sol
│   └── MarketplaceFactory.sol
├── test/
│   └── MarketplaceFactory.t.sol
└── script/
    └── DeployMarketplaceFactory.s.sol
```

Deployment script pehle factory deploy karti hai, phir factory se ek marketplace banwati hai.

## Commands

Contracts compile karne ke liye:

```bash
forge build
```

Tests chalanay ke liye:

```bash
forge test -vv
```

## Test Result

5 tests likhe gaye aur saaray passed hain:

- `testCreateMarketplaceDeploysAllThree` — ek call mein token, NFT aur marketplace deploy hotay hain; supply aur ownership creator ko milti hai.
- `testDeploymentRecordedPerCreator` — teenon addresses creator ke naam par record hotay hain.
- `testDifferentCreatorsGetSeparateDeployments` — dusray creator ko alag token aur alag deployment milti hai.
- `testFactoryMarketplaceWorksEndToEnd` — factory walay marketplace se 5 AHD approve kar ke NFT khareeda gaya; payment aur `ownerOf` check hue.
- `testGetDeploymentOutOfRangeReverts` — na-maujood deployment parhna revert hota hai.

```text
5 passed; 0 failed
```
