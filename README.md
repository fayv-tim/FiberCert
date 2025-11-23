# FiberCert

A supply chain protocol that tokenizes cotton batches, ensuring on-chain fair trade and sustainability proofs via verifiable data feeds.

## Overview

FiberCert is a blockchain-based solution built on the Stacks blockchain using Clarity smart contracts. It provides transparent tracking of cotton batches from farm to factory, with on-chain verification of fair trade practices and sustainability metrics. Each cotton batch is represented as a non-fungible token (NFT), creating an immutable record of ownership and provenance throughout the supply chain.

## Features

- **Batch Tokenization**: Each cotton batch is minted as an NFT, providing unique digital certificates
- **Fair Trade Verification**: On-chain certification of fair trade and organic compliance
- **Sustainability Tracking**: Comprehensive metrics including water usage, pesticide-free status, renewable energy percentage, fair wages, and worker safety scores
- **Carbon Footprint Monitoring**: Track and verify carbon emissions for each batch
- **Authorized Verifiers**: Decentralized oracle system with authorized third-party verifiers
- **Transfer History**: Complete audit trail of ownership transfers and location updates
- **Batch Locking**: Ability to lock batches to prevent further transfers once processed
- **Supply Chain Transparency**: Full visibility into the journey of cotton from origin to destination

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (version 3)
- **Token Standard**: Non-fungible token (NFT) implementation
- **Contract Name**: FiberCert.clar

### Data Structures

#### Cotton Batch
- Origin farm identifier
- Farmer principal address
- Weight in kilograms
- Harvest date (Unix timestamp)
- Fair trade certification status
- Organic certification status
- Carbon footprint measurement
- Verification timestamp and verifier
- Current location
- Lock status

#### Sustainability Data
- Water usage (liters)
- Pesticide-free status
- Renewable energy percentage (0-100)
- Fair wage amount paid
- Worker safety score (0-100)

#### Transfer Records
- From/to principals
- Transfer timestamp
- Location at time of transfer

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd FiberCert
```

2. Navigate to the contract directory:
```bash
cd FiberCert_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Registering a New Cotton Batch

```clarity
(contract-call? .FiberCert register-batch
  "Green Valley Farm"     ;; origin-farm
  u1000                   ;; weight-kg
  u1700000000            ;; harvest-date
  true                    ;; fair-trade-certified
  true                    ;; organic-certified
  u250                    ;; carbon-footprint
  "Maharashtra, India"    ;; current-location
)
```

### Adding Sustainability Data

```clarity
(contract-call? .FiberCert add-sustainability-data
  u1                      ;; batch-id
  u50000                  ;; water-usage-liters
  true                    ;; pesticide-free
  u75                     ;; renewable-energy-pct (75%)
  u500000                 ;; fair-wage-paid (in microSTX)
  u95                     ;; worker-safety-score (95/100)
)
```

### Verifying a Batch (Authorized Verifiers Only)

```clarity
(contract-call? .FiberCert verify-batch u1)
```

### Transferring Batch Ownership

```clarity
(contract-call? .FiberCert transfer-batch
  u1                      ;; batch-id
  'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; recipient
  "Processing Facility, Gujarat"  ;; new-location
)
```

### Locking a Batch

```clarity
(contract-call? .FiberCert lock-batch u1)
```

### Querying Batch Information

```clarity
;; Get batch details
(contract-call? .FiberCert get-batch-info u1)

;; Get sustainability information
(contract-call? .FiberCert get-sustainability-info u1)

;; Check verification status
(contract-call? .FiberCert is-batch-verified u1)

;; Get transfer history
(contract-call? .FiberCert get-transfer u1 u0)

;; Check sustainability compliance
(contract-call? .FiberCert check-sustainability-compliance u1)
```

## Contract Functions Documentation

### Public Functions

#### `register-batch`
Registers a new cotton batch and mints an NFT certificate to the farmer.

**Parameters:**
- `origin-farm` (string-ascii 100): Farm identifier
- `weight-kg` (uint): Batch weight in kilograms
- `harvest-date` (uint): Harvest timestamp
- `fair-trade-certified` (bool): Fair trade status
- `organic-certified` (bool): Organic certification status
- `carbon-footprint` (uint): Carbon emissions measurement
- `current-location` (string-ascii 100): Current location

**Returns:** Batch ID (uint)

**Access:** Any principal (farmers)

#### `add-sustainability-data`
Adds comprehensive sustainability metrics to a batch.

**Parameters:**
- `batch-id` (uint): Batch identifier
- `water-usage-liters` (uint): Water consumption
- `pesticide-free` (bool): Pesticide usage status
- `renewable-energy-pct` (uint): Renewable energy percentage (0-100)
- `fair-wage-paid` (uint): Wages paid amount
- `worker-safety-score` (uint): Safety score (0-100)

**Returns:** true on success

**Access:** Batch owner only

#### `verify-batch`
Verifies batch authenticity and data accuracy.

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** true on success

**Access:** Authorized verifiers only

#### `transfer-batch`
Transfers batch ownership and updates location.

**Parameters:**
- `batch-id` (uint): Batch identifier
- `recipient` (principal): New owner address
- `new-location` (string-ascii 100): Destination location

**Returns:** true on success

**Access:** Current batch owner

**Note:** Fails if batch is locked

#### `lock-batch`
Locks a batch to prevent further transfers.

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** true on success

**Access:** Current batch owner

#### `add-verifier`
Authorizes a new verifier (data oracle).

**Parameters:**
- `verifier` (principal): Verifier address
- `name` (string-ascii 50): Verifier name

**Returns:** true on success

**Access:** Contract owner only

#### `deactivate-verifier`
Deactivates an existing verifier.

**Parameters:**
- `verifier` (principal): Verifier address

**Returns:** true on success

**Access:** Contract owner only

### Read-Only Functions

#### `get-batch-info`
Returns complete batch information.

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** Batch data or none

#### `get-batch-owner`
Returns the current owner of a batch.

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** Owner principal or none

#### `get-sustainability-info`
Returns sustainability metrics for a batch.

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** Sustainability data or none

#### `get-transfer`
Returns specific transfer details.

**Parameters:**
- `batch-id` (uint): Batch identifier
- `transfer-index` (uint): Transfer number

**Returns:** Transfer record or none

#### `get-transfer-count`
Returns total number of transfers for a batch.

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** Transfer count

#### `is-batch-verified`
Checks if a batch has been verified.

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** true if verified, false otherwise

#### `is-authorized-verifier`
Checks if a principal is an authorized verifier.

**Parameters:**
- `verifier` (principal): Address to check

**Returns:** true if authorized and active

#### `get-batch-counter`
Returns the total number of registered batches.

**Returns:** Current batch counter

#### `check-sustainability-compliance`
Returns compliance status summary for a batch.

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** Object with fair-trade, organic, verified, and sustainability data status

## Deployment Guide

### Testing on Devnet

1. Start the local development environment:
```bash
clarinet integrate
```

2. Run tests:
```bash
clarinet test
```

### Deploying to Testnet

1. Configure your wallet in the Clarinet settings:
```bash
clarinet deployment generate --testnet
```

2. Update the settings file with your configuration:
```bash
# Edit FiberCert_contract/settings/Testnet.toml
```

3. Deploy the contract:
```bash
clarinet deployment apply --testnet
```

### Deploying to Mainnet

1. Generate mainnet deployment plan:
```bash
clarinet deployment generate --mainnet
```

2. Configure mainnet settings:
```bash
# Edit FiberCert_contract/settings/Mainnet.toml
```

3. Deploy to mainnet:
```bash
clarinet deployment apply --mainnet
```

**Important:** Ensure you have sufficient STX tokens for deployment and thoroughly test on testnet before mainnet deployment.

## Error Codes

- `u100`: Owner only - Action restricted to contract owner
- `u101`: Not found - Batch or resource does not exist
- `u102`: Unauthorized - Caller lacks permission
- `u103`: Already exists - Resource already registered
- `u104`: Invalid data - Input validation failed
- `u105`: Not verified - Batch requires verification
- `u106`: Batch locked - Transfer operations disabled

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add and deactivate verifiers
- **Batch Owners**: Can add sustainability data, transfer ownership, and lock batches
- **Authorized Verifiers**: Can verify batches after proper authorization
- **Public Access**: Anyone can register new batches and query public data

### Best Practices

1. **Verification**: Always verify batches through authorized oracles before considering data trustworthy
2. **Batch Locking**: Lock batches at final processing stage to prevent unauthorized transfers
3. **Data Validation**: The contract validates input data (weight > 0, percentages <= 100)
4. **Immutability**: Once written, batch data cannot be modified, only appended (verification, transfers)
5. **Transfer History**: Complete audit trail maintained on-chain for transparency

### Known Limitations

- Batch data cannot be modified after creation (by design for immutability)
- Locked batches cannot be unlocked (permanent operation)
- Sustainability data can be overwritten by the batch owner
- No built-in dispute resolution mechanism
- Verifier authorization is centralized to the contract owner

### Recommendations

1. Implement multi-signature requirements for critical operations in production
2. Regularly audit authorized verifiers
3. Consider implementing time-locks for sensitive operations
4. Integrate with established fair trade certification bodies
5. Establish clear governance processes for verifier authorization
6. Monitor contract events for suspicious activity

## Integration with Data Oracles

FiberCert is designed to work with verifiable data feeds. Authorized verifiers act as oracles that can:

- Validate physical batch inspections
- Confirm fair trade compliance
- Verify sustainability claims
- Authenticate harvest dates and weights

To integrate a data oracle:

1. Contract owner authorizes the oracle address using `add-verifier`
2. Oracle monitors off-chain events (inspections, certifications)
3. Oracle calls `verify-batch` with verified data
4. Verification timestamp and oracle address are recorded on-chain

## Contributing

Contributions are welcome. Please ensure all code follows Clarity best practices and includes appropriate tests.

## License

This project is provided as-is for educational and commercial use.

## Support

For issues, questions, or integration support, please open an issue in the repository or contact the development team.

---

Built with Clarity on Stacks blockchain for transparent and sustainable supply chains.
