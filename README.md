# Solidity Coding Challenge

## Prerequisites

- [Node.js](https://nodejs.org/) **v18+**
- [Hardhat](https://hardhat.org/) (already included as a dev dependency)

## Setup

Clone the repo locally and install the NPM dependencies:

```bash
npm install
```

## Task

**Build a token contract where people deposit ETH to get tokens, can transfer those tokens, and receive ETH dividends proportional to how many tokens they hold.**

The contracts consist of a mintable ERC-20 `Token` (similar to a _Wrapped ETH_ token). Callers mint tokens by depositing ETH. They can then burn their token balance to get the equivalent amount of deposited ETH back.

Token holders can receive dividend payments in ETH in proportion to their token balance relative to the total supply. Dividends are assigned by looping through the list of holders.

Dividend payments are assigned to token holders' **addresses** — meaning even if a token holder transfers or burns their tokens, they remain entitled to dividends accrued while holding.

Holder addresses are tracked efficiently using a **swap-and-pop** pattern for O(1) removal, keeping gas costs minimal regardless of how many holders exist.

---

## Architecture

![Architecture](./screenshots/architecture.png)

---

## Implementation

All logic is implemented in `contracts/Token.sol`. The contract inherits three interfaces:

- `IERC20` — standard token transfers and approvals
- `IMintableToken` — ETH-backed mint and burn
- `IDividends` — proportional dividend distribution and withdrawal

### Key Design Decisions

**1. Swap-and-Pop for O(1) Holder Removal**
Instead of shifting the array on removal (O(n) gas), the last element is swapped into the vacant slot and the array is shrunk by one. Constant cost regardless of holder count.

**2. Three Companion Mappings for the Holder Registry**
- `_holders[]` — the live list iterated during dividend distribution
- `_isHolder` — O(1) duplicate check when adding holders
- `_holderIndex` — O(1) position lookup enabling the swap-and-pop

**3. Sticky Dividends**
`_withdrawableDividend` accumulates per address and is never affected by transfers or burns. Earned dividends always survive regardless of current token balance.

---

## Running Tests

```bash
npm run test
```

### Test Results — All 11 Passing

![Test Results](./screenshots/test-passing.png)

---

## Deployment

Start a local Hardhat node in one terminal:

```bash
npx hardhat node
```

Deploy in a second terminal:

```bash
npm run deploy
```

### Deploy Output

![Deploy Output](./screenshots/deploy-output.png)

### Hardhat Node Output

![Hardhat Node](./screenshots/hardhat-node.png)

---

## Submission

Loom video walkthrough: *([link](https://www.loom.com/share/32e3c5570bde4ca7960a8ed4cce943fb))*
