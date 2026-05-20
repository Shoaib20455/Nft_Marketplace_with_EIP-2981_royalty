# NFT Marketplace System — Explanation

A complete NFT (Non-Fungible Token) marketplace system consisting of two smart contracts and accompanying tests/deployment scripts.

---

## System Architecture

### 1. NFT Contract (`Nft.sol`)

This is the core NFT contract that manages:

- **Token ownership** — Tracks who owns each NFT
- **Approval system** — Allows owners to grant temporary transfer permissions to others
- **Royalty system** — Implements EIP-2981 standard for creator royalties

**Key Features:**

- `createNFT()` — Mints new NFTs with customizable royalty percentages (max 10%)
- `transferNFT()` — Direct transfer function for owners
- `transferFrom()` — Allows approved addresses to transfer NFTs
- `giveApproval()` — Grants transfer permission to others
- Royalty calculations following the industry standard

---

### 2. Marketplace Contract (`nftMarketplace.sol`)

A secondary marketplace contract that:

- Allows NFT owners to list their tokens for sale
- Facilitates secure NFT purchases
- Automatically handles royalty payments

**Key Features:**

- `listNFTForSale()` — Lists an NFT at a specific price
- `buyNFT()` — Purchases listed NFTs and automatically distributes funds:
  - Pays seller (minus royalty)
  - Pays royalty to creator
  - Transfers NFT ownership

---

## Testing Suite

The tests verify both contracts work correctly together.

### NFT Contract Tests

1. **NFT Creation** — Verifies minting works correctly
2. **Direct Transfers** — Tests transferring NFTs between addresses
3. **Royalty Calculations** — Ensures royalties compute accurately
4. **Approval System** — Tests the permission mechanism

### Marketplace Tests

1. **Listing NFTs** — Verifies listing functionality
2. **Buying NFTs** — Tests complete purchase flow including royalty payments
3. **Ownership Verification** — Confirms ownership transfers correctly

---

## Deployment Script

The deployment script sets up the complete system:

1. Deploys the NFT contract first
2. Deploys the marketplace contract, passing the NFT contract address
3. Links them together so the marketplace can interact with NFTs

---

## How It All Works Together

### Typical User Flow

1. **Creator** mints an NFT with `createNFT()`, setting a royalty percentage
2. **Owner** lists the NFT on the marketplace with `listNFTForSale()`
3. **Buyer** purchases with `buyNFT()`:
   - Marketplace calls `transferFrom()` (requires prior approval)
   - Funds split: seller gets sale price minus royalty, creator gets royalty
4. NFT ownership transfers from seller to buyer

### Security Features

- **Ownership verification** — All operations check ownership
- **Approval system** — Prevents unauthorized transfers
- **Royalty caps** — Maximum 10% royalty to prevent abuse
- **Fund safety** — Uses `.transfer()` for secure payments

---

## Key Technical Points

1. **Royalty Standard** — Implements EIP-2981, making it compatible with major marketplaces
2. **Separation of Concerns** — NFT logic separate from marketplace logic
3. **Event Emission** — Proper events for frontends to track activity
4. **Gas Optimization** — Uses mappings for efficient storage