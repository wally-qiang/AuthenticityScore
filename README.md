# AuthenticityScore

A decentralized social influence authenticity reputation oracle built on the Stacks blockchain. This smart contract provides immutable verification and tracking of social media authenticity metrics including follower genuineness, engagement rates, and sponsored content transparency.

## Overview

AuthenticityScore addresses the growing problem of fake followers, bot engagement, and undisclosed sponsored content in social media. By leveraging blockchain technology, the contract creates an immutable, transparent record of authenticity metrics that can be independently verified and trusted.

## Features

### Core Functionality

- **User Profile Management**: Create and maintain authenticity profiles for social media influencers and content creators
- **Immutable Verification Records**: Store tamper-proof verification data submitted by authorized oracles
- **Authenticity Scoring**: Calculate comprehensive authenticity scores based on multiple weighted factors:
  - 50% follower genuineness
  - 30% engagement rate
  - 20% sponsored content transparency
- **Sponsored Content Disclosure**: Enable transparent disclosure of sponsored content with cryptographic verification
- **Engagement Metrics Tracking**: Record and analyze organic vs. bot interactions over time periods
- **Oracle Authorization System**: Manage authorized verifiers who can submit authenticity data
- **Historical Verification Trail**: Maintain complete history of all verification checks per user

### Key Metrics Tracked

- **Authenticity Score** (0-100): Overall reputation score
- **Follower Genuineness** (0-100%): Ratio of real to total followers
- **Engagement Rate** (0-100%): Interaction rate relative to content volume
- **Sponsored Content Ratio** (0-100%): Percentage of posts that are sponsored
- **Total Verifications**: Number of independent verification checks performed
- **Verification Timestamp**: Block height of last update

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest

### Contract Architecture

#### Data Structures

**User Profiles**
```clarity
{
    authenticity-score: uint,
    follower-genuineness: uint,
    engagement-rate: uint,
    sponsored-content-ratio: uint,
    total-verifications: uint,
    last-updated: uint,
    is-verified: bool
}
```

**Verification Records**
```clarity
{
    verifier: principal,
    timestamp: uint,
    authenticity-score: uint,
    follower-count: uint,
    genuine-followers: uint,
    engagement-count: uint,
    total-posts: uint,
    sponsored-posts: uint,
    metadata-hash: (string-ascii 64)
}
```

**Sponsored Content Disclosures**
```clarity
{
    is-sponsored: bool,
    sponsor: (optional principal),
    disclosed-at: uint,
    verification-hash: (string-ascii 64)
}
```

**Engagement Metrics**
```clarity
{
    total-interactions: uint,
    organic-interactions: uint,
    bot-interactions: uint,
    authenticity-rating: uint
}
```

### Constants

- **Score Range**: 0-100
- **Default Oracle Fee**: 1,000,000 microSTX
- **Initial Authenticity Score**: 50 (for new profiles)

### Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Invalid score (outside 0-100 range)
- `u104`: Unauthorized verifier
- `u105`: Invalid percentage value

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16.0.0 or higher
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/authenticity-score.git
cd authenticity-score
```

2. Navigate to the contract directory:
```bash
cd AuthenticityScore_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### For Users (Influencers/Content Creators)

#### Create an Authenticity Profile

```clarity
(contract-call? .AuthenticityScore create-profile)
```

Creates a new profile with default values. Initial authenticity score is set to 50.

#### Disclose Sponsored Content

```clarity
(contract-call? .AuthenticityScore disclose-sponsored-content
    "content-id-12345"
    (some 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
    "hash-of-verification-data")
```

Transparently disclose sponsored content with optional sponsor principal and verification hash.

#### Query Your Profile

```clarity
(contract-call? .AuthenticityScore get-user-profile tx-sender)
```

### For Authorized Verifiers (Oracles)

#### Submit Verification Data

```clarity
(contract-call? .AuthenticityScore submit-verification
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; user
    u75                                          ;; authenticity-score
    u10000                                       ;; follower-count
    u8500                                        ;; genuine-followers
    u5000                                        ;; engagement-count
    u100                                         ;; total-posts
    u15                                          ;; sponsored-posts
    "ipfs-hash-of-verification-metadata")
```

Submits comprehensive verification data. The contract automatically calculates and updates:
- Follower genuineness: 85% (8500/10000)
- Engagement rate: 50% (5000/100)
- Sponsored content ratio: 15% (15/100)

#### Record Engagement Metrics

```clarity
(contract-call? .AuthenticityScore record-engagement-metrics
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; user
    u202602                                      ;; period (e.g., 202602 for Feb 2026)
    u10000                                       ;; total-interactions
    u8500                                        ;; organic-interactions
    u1500)                                       ;; bot-interactions
```

### For Contract Owner (Admin)

#### Authorize a Verifier

```clarity
(contract-call? .AuthenticityScore authorize-verifier
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Revoke a Verifier

```clarity
(contract-call? .AuthenticityScore revoke-verifier
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Update Oracle Fee

```clarity
(contract-call? .AuthenticityScore set-oracle-fee u2000000)
```

Sets the oracle verification fee to 2 STX (2,000,000 microSTX).

### Read-Only Queries

#### Get User Profile

```clarity
(contract-call? .AuthenticityScore get-user-profile
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Get Verification Record

```clarity
(contract-call? .AuthenticityScore get-verification-record
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u1)  ;; verification-id
```

#### Get Verification Count

```clarity
(contract-call? .AuthenticityScore get-verification-count
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Check Verifier Authorization

```clarity
(contract-call? .AuthenticityScore is-authorized-verifier
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Get Sponsored Content Disclosure

```clarity
(contract-call? .AuthenticityScore get-sponsored-disclosure
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    "content-id-12345")
```

#### Get Engagement Metrics

```clarity
(contract-call? .AuthenticityScore get-engagement-metrics
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u202602)
```

#### Calculate Overall Authenticity

```clarity
(contract-call? .AuthenticityScore calculate-overall-authenticity
    u85   ;; follower-genuineness
    u50   ;; engagement-rate
    u15)  ;; sponsored-ratio
```

Returns weighted authenticity score based on the formula:
- (85 * 0.50) + (50 * 0.30) + ((100-15) * 0.20) = 42.5 + 15 + 17 = 74.5

## Contract Functions Documentation

### Public Functions

#### create-profile
```clarity
(define-public (create-profile))
```
Creates a new user profile with default values. Can only be called once per principal.
- **Returns**: `(ok true)` on success
- **Errors**: `err-already-exists` if profile exists

#### submit-verification
```clarity
(define-public (submit-verification
    (user principal)
    (authenticity-score uint)
    (follower-count uint)
    (genuine-followers uint)
    (engagement-count uint)
    (total-posts uint)
    (sponsored-posts uint)
    (metadata-hash (string-ascii 64))))
```
Submits verification data for a user. Only authorized verifiers can call this function.
- **Access**: Authorized verifiers only
- **Returns**: `(ok true)` on success
- **Errors**: `err-unauthorized`, `err-invalid-score`

#### disclose-sponsored-content
```clarity
(define-public (disclose-sponsored-content
    (content-id (string-ascii 64))
    (sponsor (optional principal))
    (verification-hash (string-ascii 64))))
```
Records a sponsored content disclosure with optional sponsor information.
- **Returns**: `(ok true)` on success

#### record-engagement-metrics
```clarity
(define-public (record-engagement-metrics
    (user principal)
    (period uint)
    (total-interactions uint)
    (organic-interactions uint)
    (bot-interactions uint)))
```
Records engagement metrics for a specific period. Only authorized verifiers can call this.
- **Access**: Authorized verifiers only
- **Returns**: `(ok true)` on success
- **Errors**: `err-unauthorized`

#### authorize-verifier
```clarity
(define-public (authorize-verifier (verifier principal)))
```
Grants verification privileges to a principal.
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

#### revoke-verifier
```clarity
(define-public (revoke-verifier (verifier principal)))
```
Removes verification privileges from a principal.
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

#### set-oracle-fee
```clarity
(define-public (set-oracle-fee (new-fee uint)))
```
Updates the oracle verification fee.
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

### Read-Only Functions

#### get-user-profile
```clarity
(define-read-only (get-user-profile (user principal)))
```
Returns the complete profile for a user or `none` if not found.

#### get-verification-record
```clarity
(define-read-only (get-verification-record (user principal) (verification-id uint)))
```
Returns a specific verification record or `none` if not found.

#### get-verification-count
```clarity
(define-read-only (get-verification-count (user principal)))
```
Returns the total number of verifications performed for a user.

#### get-sponsored-disclosure
```clarity
(define-read-only (get-sponsored-disclosure (user principal) (content-id (string-ascii 64))))
```
Returns sponsored content disclosure information or `none` if not found.

#### get-engagement-metrics
```clarity
(define-read-only (get-engagement-metrics (user principal) (period uint)))
```
Returns engagement metrics for a specific period or `none` if not found.

#### is-authorized-verifier
```clarity
(define-read-only (is-authorized-verifier (verifier principal)))
```
Returns `true` if the principal is an authorized verifier, `false` otherwise.

#### get-oracle-fee
```clarity
(define-read-only (get-oracle-fee))
```
Returns the current oracle verification fee in microSTX.

#### calculate-overall-authenticity
```clarity
(define-read-only (calculate-overall-authenticity
    (follower-genuineness uint)
    (engagement-rate uint)
    (sponsored-ratio uint)))
```
Calculates a weighted authenticity score using the formula:
- 50% follower genuineness
- 30% engagement rate
- 20% inverse sponsored ratio (transparency bonus)

## Deployment Guide

### Deploy to Devnet

1. Configure devnet settings in `settings/Devnet.toml`:
```toml
[network]
name = "devnet"
```

2. Deploy using Clarinet:
```bash
clarinet integrate
```

### Deploy to Testnet

1. Configure your testnet account:
```bash
stx make-keychain -t > keychain.json
```

2. Update `settings/Testnet.toml` with your configuration:
```toml
[network]
name = "testnet"

[accounts.deployer]
mnemonic = "your mnemonic here"
```

3. Deploy the contract:
```bash
clarinet deploy --testnet
```

### Deploy to Mainnet

1. Ensure thorough testing on testnet

2. Configure mainnet settings in `settings/Mainnet.toml`:
```toml
[network]
name = "mainnet"

[accounts.deployer]
mnemonic = "your secure mnemonic here"
```

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

**WARNING**: Mainnet deployment is irreversible. Ensure all testing is complete.

### Post-Deployment Steps

1. **Authorize Initial Verifiers**: Call `authorize-verifier` for each oracle that will provide verification data

2. **Set Oracle Fee**: Adjust the oracle fee if needed using `set-oracle-fee`

3. **Document Contract Address**: Record the deployed contract address for integration

4. **Verify Contract**: Use block explorers to verify the contract deployment:
   - Testnet: https://explorer.hiro.so/?chain=testnet
   - Mainnet: https://explorer.hiro.so/

## Security Notes

### Access Control

- **Contract Owner**: Only the deployer (contract owner) can authorize/revoke verifiers and modify oracle fees
- **Authorized Verifiers**: Only pre-authorized principals can submit verification data and engagement metrics
- **User Control**: Users can only create their own profile and disclose their own sponsored content

### Immutability Guarantees

- Verification records are immutable once written
- Historical verification data cannot be modified or deleted
- Sponsored content disclosures are permanent and transparent

### Data Integrity

- All authenticity scores are validated to be within 0-100 range
- Calculations use integer arithmetic to prevent precision loss
- Zero-division protection in all percentage calculations

### Best Practices

1. **Verifier Selection**: Only authorize reputable oracle services with proven track records
2. **Regular Audits**: Periodically review authorized verifiers and revoke compromised accounts
3. **Metadata Hashing**: Store detailed verification data off-chain (e.g., IPFS) and reference via hash
4. **Multi-Verifier Approach**: Require multiple independent verifications for high-value profiles
5. **Verification Frequency**: Implement regular verification schedules to maintain data freshness

### Known Limitations

- Contract does not implement financial flows (oracle fees are defined but not enforced)
- No built-in dispute resolution mechanism for contested verifications
- Profile deletion is not supported (by design for immutability)
- Maximum string length for content-id and hashes is 64 ASCII characters

### Audit Recommendations

Before mainnet deployment, consider professional security audits focusing on:
- Access control logic verification
- Arithmetic overflow/underflow scenarios
- Gas optimization for large-scale usage
- Oracle manipulation attack vectors
- Data consistency across related maps

## Integration Examples

### Web3 Application Integration

```javascript
import { StacksTestnet } from '@stacks/network';
import {
    makeContractCall,
    broadcastTransaction,
    AnchorMode
} from '@stacks/transactions';

async function createProfile(senderKey) {
    const network = new StacksTestnet();

    const txOptions = {
        contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
        contractName: 'AuthenticityScore',
        functionName: 'create-profile',
        functionArgs: [],
        senderKey: senderKey,
        network: network,
        anchorMode: AnchorMode.Any,
    };

    const transaction = await makeContractCall(txOptions);
    const broadcastResponse = await broadcastTransaction(transaction, network);
    return broadcastResponse;
}
```

### Oracle Service Integration

```javascript
async function submitVerification(oracleKey, userData) {
    const txOptions = {
        contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
        contractName: 'AuthenticityScore',
        functionName: 'submit-verification',
        functionArgs: [
            principalCV(userData.userAddress),
            uintCV(userData.authenticityScore),
            uintCV(userData.followerCount),
            uintCV(userData.genuineFollowers),
            uintCV(userData.engagementCount),
            uintCV(userData.totalPosts),
            uintCV(userData.sponsoredPosts),
            stringAsciiCV(userData.metadataHash)
        ],
        senderKey: oracleKey,
        network: network,
        anchorMode: AnchorMode.Any,
    };

    const transaction = await makeContractCall(txOptions);
    return await broadcastTransaction(transaction, network);
}
```

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass: `clarinet test`
5. Submit a pull request with detailed description

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Contact the development team
- Review documentation at https://docs.stacks.co/

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Special thanks to the Stacks community and Hiro Systems for development tools and infrastructure.
