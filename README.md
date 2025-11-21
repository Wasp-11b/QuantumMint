# QuantumMint

A decentralized protocol built on the Stacks blockchain that provides synthetic exposure to quantum computing advancements, qubit research, and quantum hardware/software development through fungible tokens.

## Overview

QuantumMint enables users to gain exposure to quantum technology breakthroughs without directly owning quantum computing infrastructure. The protocol tracks key quantum computing metrics and creates a synthetic index that represents the state of quantum computing advancement globally.

## Features

- **Synthetic Token Minting**: Create quantum tokens (QMNT) representing synthetic exposure to quantum computing metrics
- **Position Management**: Track and manage user positions with average entry pricing
- **Quantum Metrics Tracking**: Monitor key quantum computing indicators including:
  - Qubit Count
  - Quantum Volume
  - Gate Fidelity
  - Coherence Time
- **Oracle System**: Authorized oracles update quantum metrics and index prices
- **PnL Calculation**: Real-time profit and loss calculation for positions
- **Protocol Fees**: Configurable fee structure (default 0.5%)
- **Emergency Controls**: Contract pause/unpause functionality
- **SIP-010 Compliance**: Full fungible token standard implementation

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: QMNT
- **Token Name**: QuantumMint Synthetic Token
- **Decimals**: 6
- **Base Price Unit**: Micro-units (1,000,000 = 1.0)

### Quantum Metrics

The protocol tracks four primary quantum computing metrics with weighted importance:

| Metric ID | Name | Weight | Description |
|-----------|------|--------|-------------|
| 1 | Qubit Count | 25% | Total number of functional qubits |
| 2 | Quantum Volume | 30% | Overall quantum computing power metric |
| 3 | Gate Fidelity | 25% | Accuracy of quantum gate operations (basis points) |
| 4 | Coherence Time | 20% | Duration qubits maintain quantum state (microseconds) |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0 or higher)
- [Node.js](https://nodejs.org/) (v18 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd QuantumMint
```

2. Navigate to the contract directory:
```bash
cd QuantumMint_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## Usage Examples

### Initialize Metrics (Owner Only)

```clarity
(contract-call? .QuantumMint initialize-metrics)
```

This initializes the quantum metrics with default values:
- Qubit Count: 100
- Quantum Volume: 64
- Gate Fidelity: 99.50%
- Coherence Time: 500 microseconds

### Mint Quantum Tokens

```clarity
(contract-call? .QuantumMint mint-quantum-tokens u1000000)
```

Mints 1.0 QMNT token (1,000,000 micro-units). A protocol fee is deducted automatically.

### Burn Quantum Tokens

```clarity
(contract-call? .QuantumMint burn-quantum-tokens u500000)
```

Burns 0.5 QMNT tokens (500,000 micro-units) from the caller's position.

### Transfer Tokens

```clarity
(contract-call? .QuantumMint transfer u100000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 none)
```

Transfers 0.1 QMNT tokens to another address.

### Check Balance

```clarity
(contract-call? .QuantumMint get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### View Position Details

```clarity
(contract-call? .QuantumMint get-position tx-sender)
```

Returns position data including token balance, average entry price, last update block, and position ID.

### Calculate PnL

```clarity
(contract-call? .QuantumMint calculate-pnl tx-sender)
```

Returns unrealized profit/loss, profit status, current value, and cost basis.

### Check Current Price

```clarity
(contract-call? .QuantumMint get-quantum-price)
```

## Contract Functions Documentation

### Public Functions

#### User Functions

**`mint-quantum-tokens(amount: uint)`**
- Creates new quantum tokens for the caller
- Deducts protocol fee from minted amount
- Updates or creates position tracking
- Requires: Contract not paused, amount > 0
- Returns: Net amount minted after fees

**`burn-quantum-tokens(amount: uint)`**
- Burns quantum tokens from caller's balance
- Updates or closes position if balance reaches zero
- Requires: Contract not paused, sufficient balance, existing position
- Returns: Amount burned

**`transfer(amount: uint, sender: principal, recipient: principal, memo: optional buff)`**
- Transfers tokens between addresses
- Includes optional memo field
- Requires: Contract not paused, sender authorization, amount > 0
- Returns: Success boolean

#### Oracle Functions

**`update-quantum-price(new-price: uint)`**
- Updates the quantum index price
- Emits price-updated event
- Requires: Authorized oracle or contract owner
- Returns: Success boolean

**`update-quantum-metric(metric-id: uint, new-value: uint)`**
- Updates a specific quantum metric value
- Preserves metric weight
- Emits metric-updated event
- Requires: Authorized oracle or contract owner
- Returns: Success boolean

#### Admin Functions

**`initialize-metrics()`**
- Sets up initial quantum metrics with default values
- Can only be called once by contract owner
- Returns: Success boolean

**`authorize-oracle(oracle: principal)`**
- Grants oracle permissions to an address
- Requires: Contract owner
- Returns: Success boolean

**`revoke-oracle(oracle: principal)`**
- Removes oracle permissions from an address
- Requires: Contract owner
- Returns: Success boolean

**`pause-contract()`**
- Pauses all token operations (mint, burn, transfer)
- Requires: Contract owner
- Returns: Success boolean

**`unpause-contract()`**
- Resumes all token operations
- Requires: Contract owner
- Returns: Success boolean

**`update-protocol-fee(new-fee: uint)`**
- Updates the protocol fee percentage (in basis points)
- Maximum allowed: 1000 (10%)
- Requires: Contract owner
- Returns: Success boolean

### Read-Only Functions

**`get-balance(user: principal)`**
- Returns token balance for specified user

**`get-total-supply()`**
- Returns total supply of quantum tokens

**`get-quantum-price()`**
- Returns current quantum index price

**`get-position(user: principal)`**
- Returns position data for user (balance, entry price, update block, position ID)

**`get-metric(metric-id: uint)`**
- Returns quantum metric data (value, weight, last update)

**`is-oracle(address: principal)`**
- Checks if address has oracle permissions

**`is-paused()`**
- Returns contract pause status

**`get-protocol-fee()`**
- Returns current protocol fee percentage

**`get-protocol-stat(stat-key: string-ascii)`**
- Returns protocol statistics by key

**`calculate-pnl(user: principal)`**
- Calculates unrealized PnL for user's position
- Returns: unrealized-pnl, is-profit, current-value, cost-basis

**`get-name()`**
- Returns token name: "QuantumMint Synthetic Token"

**`get-symbol()`**
- Returns token symbol: "QMNT"

**`get-decimals()`**
- Returns token decimals: 6

**`get-token-uri()`**
- Returns token metadata URI

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and initialize:
```clarity
(contract-call? .QuantumMint initialize-metrics)
```

3. Authorize test oracle:
```clarity
(contract-call? .QuantumMint authorize-oracle 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Testnet Deployment

1. Configure Testnet settings in `settings/Testnet.toml`

2. Deploy contract:
```bash
clarinet deployments apply --testnet
```

3. Initialize metrics via Stacks CLI or web interface

4. Set up oracle addresses

### Mainnet Deployment

1. Review and audit all contract code

2. Configure Mainnet settings in `settings/Mainnet.toml`

3. Deploy contract:
```bash
clarinet deployments apply --mainnet
```

4. Execute post-deployment checklist:
   - Initialize quantum metrics
   - Authorize production oracles
   - Verify fee settings
   - Test core functions with small amounts
   - Monitor initial transactions

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to initialize metrics, manage oracles, pause contract, and update fees
- **Authorized Oracles**: Can update quantum price and metrics
- **Users**: Can only mint, burn, and transfer their own tokens

### Safety Mechanisms

1. **Emergency Pause**: Owner can pause all token operations in case of emergency
2. **Fee Cap**: Protocol fees are capped at 10% maximum
3. **Input Validation**: All amounts and prices must be greater than zero
4. **Balance Checks**: Burns require sufficient balance
5. **Authorization Checks**: Oracle functions require explicit authorization

### Best Practices

- Always verify oracle addresses before authorization
- Monitor quantum metric updates for anomalies
- Keep private keys secure for owner and oracle accounts
- Test all operations on testnet before mainnet deployment
- Implement monitoring for price update frequency
- Set up alerts for large mint/burn operations
- Regular audits of protocol statistics

### Known Limitations

- Price updates depend on oracle reliability
- No built-in oracle dispute mechanism
- Position PnL is unrealized until tokens are burned
- Protocol fees are non-refundable
- No slippage protection for large positions

### Audit Recommendations

Before production use, consider professional audits focusing on:
- Oracle manipulation resistance
- Fee calculation edge cases
- Position tracking accuracy
- Access control implementation
- Reentrancy patterns
- Integer overflow/underflow scenarios

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-authorized | Caller lacks required authorization |
| u102 | err-invalid-amount | Amount must be greater than zero |
| u103 | err-insufficient-balance | Insufficient token balance |
| u104 | err-position-not-found | No position exists for user |
| u105 | err-invalid-price | Price must be greater than zero |
| u106 | err-contract-paused | Contract operations are paused |

## Testing

Run the test suite:
```bash
npm test
```

Run tests with coverage report:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

## License

ISC

## Contributing

Contributions are welcome! Please ensure all tests pass and follow Clarity best practices.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Disclaimer

This protocol provides synthetic exposure to quantum computing metrics and does not represent ownership of actual quantum computing assets. The value of QMNT tokens depends on oracle-provided data and market dynamics. Use at your own risk.
