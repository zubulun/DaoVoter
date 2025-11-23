# DaoVoter

A Clarity smart contract for minting contribution tokens to DAO members, quantifying on-chain participation and governance power on the Stacks blockchain.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

DaoVoter is a fungible token smart contract designed to track and quantify member contributions within a Decentralized Autonomous Organization (DAO). The contract mints "DAO Contribution Tokens" (DCT) to members based on their participation, enabling transparent governance power distribution.

## Features

- **Fungible Contribution Tokens**: Mint tokens to quantify member contributions
- **Member Management**: Register, activate, and deactivate DAO members
- **Admin System**: Multi-admin support with owner-controlled permissions
- **Transfer Capabilities**: Members can transfer tokens with optional memo support
- **Burn Mechanism**: Token holders can burn their own tokens
- **Minting Controls**: Owner can enable/disable minting functionality
- **Governance Power Tracking**: Built-in function to query governance power based on token balance
- **Contribution Tracking**: Automatic tracking of contribution counts per member

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Token Name | DAO Contribution Token |
| Token Symbol | DCT |
| Decimals | 0 |
| Blockchain | Stacks |
| Language | Clarity |
| Version | 1.0.0 |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-INVALID-AMOUNT | Amount must be greater than zero |
| u102 | ERR-MEMBER-EXISTS | Member is already registered |
| u103 | ERR-NOT-MEMBER | Address is not a registered member |
| u104 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance for operation |

### Data Structures

**Member Data Map**
```clarity
{
  joined-at: uint,           ;; Block height when member joined
  contribution-count: uint,  ;; Total contributions received
  is-active: bool            ;; Active membership status
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher) - For running tests
- [Stacks Wallet](https://www.hiro.so/wallet) - For deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-username/DaoVoter.git
cd DaoVoter
```

2. Install dependencies:
```bash
cd DaoVoter_contract
npm install
```

3. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Starting a Local Development Console

```bash
cd DaoVoter_contract
clarinet console
```

### Register a New Member

```clarity
;; As contract owner or admin
(contract-call? .DaoVoter register-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Mint Contribution Tokens

```clarity
;; Mint 100 tokens to a member
(contract-call? .DaoVoter mint-contribution 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u100)
```

### Transfer Tokens

```clarity
;; Transfer 50 tokens to another member
(contract-call? .DaoVoter transfer u50 tx-sender 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG none)

;; Transfer with memo
(contract-call? .DaoVoter transfer u50 tx-sender 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG (some 0x48656C6C6F))
```

### Check Balance and Governance Power

```clarity
;; Get token balance
(contract-call? .DaoVoter get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get governance power
(contract-call? .DaoVoter get-governance-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Burn Tokens

```clarity
;; Burn 25 of your own tokens
(contract-call? .DaoVoter burn u25)
```

### Admin Management

```clarity
;; Add a new admin (owner only)
(contract-call? .DaoVoter add-admin 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Remove an admin (owner only)
(contract-call? .DaoVoter remove-admin 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## Contract Functions

### Public Functions

#### `register-member`
Registers a new DAO member.
- **Parameters**: `member` (principal)
- **Authorization**: Admin only
- **Returns**: `(ok true)` on success

#### `mint-contribution`
Mints contribution tokens to a registered member.
- **Parameters**: `recipient` (principal), `amount` (uint)
- **Authorization**: Admin only (minting must be enabled)
- **Returns**: `(ok true)` on success

#### `transfer`
Transfers tokens between members.
- **Parameters**: `amount` (uint), `sender` (principal), `recipient` (principal), `memo` (optional buff 34)
- **Authorization**: Sender must be tx-sender
- **Returns**: `(ok true)` on success

#### `add-admin`
Adds a new admin to the contract.
- **Parameters**: `new-admin` (principal)
- **Authorization**: Contract owner only
- **Returns**: `(ok true)` on success

#### `remove-admin`
Removes an admin from the contract.
- **Parameters**: `admin` (principal)
- **Authorization**: Contract owner only (cannot remove owner)
- **Returns**: `(ok true)` on success

#### `deactivate-member`
Deactivates a member's status.
- **Parameters**: `member` (principal)
- **Authorization**: Admin only
- **Returns**: `(ok true)` on success

#### `reactivate-member`
Reactivates a previously deactivated member.
- **Parameters**: `member` (principal)
- **Authorization**: Admin only
- **Returns**: `(ok true)` on success

#### `set-minting-enabled`
Enables or disables minting functionality.
- **Parameters**: `enabled` (bool)
- **Authorization**: Contract owner only
- **Returns**: `(ok true)` on success

#### `burn`
Burns tokens from the caller's balance.
- **Parameters**: `amount` (uint)
- **Authorization**: Any token holder (burns own tokens only)
- **Returns**: `(ok true)` on success

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-balance` | `account` (principal) | `(ok uint)` | Get token balance of an account |
| `get-total-supply` | none | `(ok uint)` | Get total token supply |
| `get-member-info` | `member` (principal) | `(optional {...})` | Get member details |
| `is-member` | `account` (principal) | `bool` | Check if address is active member |
| `is-admin` | `account` (principal) | `bool` | Check if address is admin |
| `get-total-members` | none | `(ok uint)` | Get total registered members |
| `get-total-contributions` | none | `(ok uint)` | Get total minted contributions |
| `is-minting-enabled` | none | `(ok bool)` | Check if minting is enabled |
| `get-governance-power` | `account` (principal) | `(ok uint)` | Get governance power (token balance) |
| `get-name` | none | `(ok "DAO Contribution Token")` | Get token name |
| `get-symbol` | none | `(ok "DCT")` | Get token symbol |
| `get-decimals` | none | `(ok u0)` | Get token decimals |
| `get-token-uri` | none | `(ok none)` | Get token URI (not set) |

## Deployment Guide

### Testnet Deployment

1. Configure your deployment settings in `DaoVoter_contract/settings/Testnet.toml`

2. Ensure you have testnet STX tokens for deployment fees

3. Deploy using Clarinet:
```bash
cd DaoVoter_contract
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure mainnet settings in `DaoVoter_contract/settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy using Clarinet:
```bash
cd DaoVoter_contract
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Steps

1. Verify the contract deployment on the Stacks Explorer
2. Add initial admins using `add-admin`
3. Register founding members using `register-member`
4. Mint initial contribution tokens to founding members

## Security Notes

### Access Control

- **Contract Owner**: The deployer address is permanently set as the contract owner and cannot be changed. The owner has exclusive rights to:
  - Add and remove admins
  - Toggle minting functionality
  - Cannot be removed as admin

- **Admins**: Can register members, mint tokens, and manage member status but cannot modify admin roles

- **Members**: Can only transfer their own tokens and burn their own tokens

### Important Considerations

1. **Immutable Owner**: The contract owner is set at deployment time and cannot be transferred. Deploy from a secure, accessible wallet.

2. **No Token Recovery**: There is no mechanism to recover tokens sent to incorrect addresses.

3. **Member-Only Transfers**: Tokens can only be transferred to registered, active members. This prevents accidental transfers to non-member addresses.

4. **Minting Controls**: The owner can disable minting at any time using `set-minting-enabled`. This should be used cautiously as it affects all admins.

5. **No Supply Cap**: There is no maximum supply limit on the token. Consider implementing governance around minting policies.

6. **Integer-Only Tokens**: Tokens have 0 decimals, meaning all amounts are whole numbers.

7. **Burn Reduces Supply**: Burning tokens reduces the total contributions counter, which may affect governance calculations.

### Recommended Practices

- Use a multisig wallet for the contract owner address when deploying to mainnet
- Establish clear governance policies for minting tokens before deployment
- Regularly audit admin list and remove unused admin accounts
- Document all minting decisions for transparency
- Consider implementing time-locks for critical operations in production environments

## Testing

Run the test suite:
```bash
cd DaoVoter_contract
npm test
```

Or using Clarinet directly:
```bash
clarinet test
```

## License

This project is open source. Please check the repository for license details.

---

For questions, issues, or contributions, please open an issue on the GitHub repository.
