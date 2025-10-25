# ConserveChain

A comprehensive smart contract framework for managing natural resource protection, wildlife conservation, and biodiversity tracking on the Stacks blockchain. ConserveChain enables transparent, immutable record-keeping for protected areas, wildlife species, conservation activities, and authorized conservationists.

## Overview

ConserveChain provides a decentralized platform for conservation organizations, wildlife managers, and environmental agencies to coordinate and document their conservation efforts. The contract ensures accountability, enables data sharing across organizations, and creates a permanent record of conservation activities and wildlife populations.

## Features

### Core Functionality

- **Conservationist Management**: Register and authorize conservation personnel with role-based access control
- **Protected Reserve Registry**: Create and manage protected areas with detailed metadata including location, size, and management information
- **Wildlife Species Tracking**: Register and monitor wildlife species with conservation status and population estimates
- **Conservation Activity Logging**: Record and verify conservation activities such as patrols, habitat restoration, and anti-poaching operations
- **Wildlife Sighting Reports**: Document wildlife observations with location data and verification mechanisms
- **Species-Reserve Mapping**: Track which species are present in specific protected areas
- **Verification System**: Two-tier verification for activities and sightings to ensure data integrity

### Conservation Status Levels

The contract implements a standardized four-tier conservation status system:

1. **Critical** (Status 1): Species facing immediate extinction risk
2. **Endangered** (Status 2): Species at high risk of extinction
3. **Vulnerable** (Status 3): Species facing medium-term threats
4. **Stable** (Status 4): Species with healthy populations

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 3
- **Epoch**: Latest

### Smart Contract Architecture

#### Data Structures

**Conservationists Map**
```clarity
{
  name: string-ascii 100,
  role: string-ascii 50,
  authorized: bool,
  registered-at: uint
}
```

**Reserves Map**
```clarity
{
  name: string-ascii 100,
  location: string-ascii 200,
  area-size: uint,  ;; in hectares
  manager: principal,
  established-at: uint,
  active: bool
}
```

**Species Map**
```clarity
{
  common-name: string-ascii 100,
  scientific-name: string-ascii 100,
  conservation-status: uint,
  population-estimate: uint,
  registered-by: principal,
  registered-at: uint
}
```

**Activities Map**
```clarity
{
  reserve-id: uint,
  activity-type: string-ascii 50,
  description: string-ascii 500,
  conducted-by: principal,
  timestamp: uint,
  verified: bool
}
```

**Sightings Map**
```clarity
{
  species-id: uint,
  reserve-id: uint,
  count: uint,
  location-notes: string-ascii 200,
  reported-by: principal,
  timestamp: uint,
  verified: bool
}
```

#### Error Codes

- `u100` - Owner-only operation
- `u101` - Not authorized
- `u102` - Entry already exists
- `u103` - Entry not found
- `u104` - Invalid conservation status
- `u105` - Invalid parameters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ConserveChain
```

2. Navigate to the contract directory:
```bash
cd ConserveChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering a Conservationist

Only the contract owner can register new conservationists:

```clarity
(contract-call? .ConserveChain register-conservationist
  "John Smith"
  "Wildlife Ranger")
```

### Creating a Protected Reserve

Authorized conservationists can register new protected areas:

```clarity
(contract-call? .ConserveChain register-reserve
  "Serengeti National Park"
  "Northern Tanzania, East Africa"
  u1476300  ;; 14,763 square kilometers
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Registering a Wildlife Species

```clarity
(contract-call? .ConserveChain register-species
  "African Elephant"
  "Loxodonta africana"
  u2  ;; Endangered
  u415000)  ;; Population estimate
```

### Linking Species to Reserve

```clarity
(contract-call? .ConserveChain add-species-to-reserve
  u1  ;; reserve-id
  u1) ;; species-id
```

### Recording Conservation Activity

```clarity
(contract-call? .ConserveChain record-activity
  u1  ;; reserve-id
  "anti-poaching"
  "Night patrol in sector 5, no incidents detected, 3 rangers participated")
```

### Reporting Wildlife Sighting

```clarity
(contract-call? .ConserveChain report-sighting
  u1  ;; species-id
  u1  ;; reserve-id
  u12  ;; count
  "Near waterhole coordinates: -2.333, 34.833")
```

### Updating Species Data

Update conservation status and population estimates:

```clarity
(contract-call? .ConserveChain update-species-data
  u1  ;; species-id
  u3  ;; new status: Vulnerable
  u450000)  ;; updated population
```

### Querying Data

Retrieve conservationist information:
```clarity
(contract-call? .ConserveChain get-conservationist
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

Get reserve details:
```clarity
(contract-call? .ConserveChain get-reserve u1)
```

Check species presence in reserve:
```clarity
(contract-call? .ConserveChain is-species-in-reserve u1 u1)
```

Get system counters:
```clarity
(contract-call? .ConserveChain get-counters)
```

## Contract Functions Documentation

### Public Functions (State-Changing)

#### Conservationist Management

**`register-conservationist`**
- **Parameters**: `name` (string-ascii 100), `role` (string-ascii 50)
- **Access**: Contract owner only
- **Description**: Registers a new conservationist with authorization
- **Returns**: `(response bool uint)`

**`set-conservationist-authorization`**
- **Parameters**: `conservationist` (principal), `authorized` (bool)
- **Access**: Contract owner only
- **Description**: Updates authorization status for a conservationist
- **Returns**: `(response bool uint)`

#### Reserve Management

**`register-reserve`**
- **Parameters**: `name` (string-ascii 100), `location` (string-ascii 200), `area-size` (uint), `manager` (principal)
- **Access**: Authorized conservationists
- **Description**: Creates a new protected reserve entry
- **Returns**: `(response bool uint)`

**`update-reserve-status`**
- **Parameters**: `reserve-id` (uint), `active` (bool)
- **Access**: Contract owner only
- **Description**: Activates or deactivates a reserve
- **Returns**: `(response bool uint)`

#### Species Management

**`register-species`**
- **Parameters**: `common-name` (string-ascii 100), `scientific-name` (string-ascii 100), `conservation-status` (uint), `population-estimate` (uint)
- **Access**: Authorized conservationists
- **Description**: Registers a new wildlife species for tracking
- **Returns**: `(response bool uint)`

**`update-species-data`**
- **Parameters**: `species-id` (uint), `conservation-status` (uint), `population-estimate` (uint)
- **Access**: Authorized conservationists
- **Description**: Updates species conservation status and population
- **Returns**: `(response bool uint)`

**`add-species-to-reserve`**
- **Parameters**: `reserve-id` (uint), `species-id` (uint)
- **Access**: Authorized conservationists
- **Description**: Links a species to a protected reserve
- **Returns**: `(response bool uint)`

#### Activity & Sighting Management

**`record-activity`**
- **Parameters**: `reserve-id` (uint), `activity-type` (string-ascii 50), `description` (string-ascii 500)
- **Access**: Authorized conservationists
- **Description**: Records a conservation activity
- **Returns**: `(response bool uint)`

**`verify-activity`**
- **Parameters**: `activity-id` (uint)
- **Access**: Contract owner only
- **Description**: Verifies a recorded conservation activity
- **Returns**: `(response bool uint)`

**`report-sighting`**
- **Parameters**: `species-id` (uint), `reserve-id` (uint), `count` (uint), `location-notes` (string-ascii 200)
- **Access**: Authorized conservationists
- **Description**: Reports a wildlife sighting
- **Returns**: `(response bool uint)`

**`verify-sighting`**
- **Parameters**: `sighting-id` (uint)
- **Access**: Contract owner only
- **Description**: Verifies a reported wildlife sighting
- **Returns**: `(response bool uint)`

### Read-Only Functions (Query)

**`is-authorized`**
- **Parameters**: `user` (principal)
- **Returns**: `bool` - Authorization status

**`is-valid-status`**
- **Parameters**: `status` (uint)
- **Returns**: `bool` - Validity of conservation status value

**`get-conservationist`**
- **Parameters**: `user` (principal)
- **Returns**: `(response (optional map) uint)` - Conservationist details

**`get-reserve`**
- **Parameters**: `reserve-id` (uint)
- **Returns**: `(response (optional map) uint)` - Reserve details

**`get-species`**
- **Parameters**: `species-id` (uint)
- **Returns**: `(response (optional map) uint)` - Species details

**`get-activity`**
- **Parameters**: `activity-id` (uint)
- **Returns**: `(response (optional map) uint)` - Activity details

**`get-sighting`**
- **Parameters**: `sighting-id` (uint)
- **Returns**: `(response (optional map) uint)` - Sighting details

**`is-species-in-reserve`**
- **Parameters**: `reserve-id` (uint), `species-id` (uint)
- **Returns**: `(response (optional map) uint)` - Species presence data

**`get-counters`**
- **Parameters**: None
- **Returns**: `(response map uint)` - Current system counters

**`get-contract-owner`**
- **Parameters**: None
- **Returns**: `(response principal uint)` - Contract owner principal

## Deployment Guide

### Development Environment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract ConserveChain
```

3. Test contract functions in the console

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p testnet
```

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Prepare deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

**IMPORTANT**: Ensure you have sufficient STX tokens for deployment fees and thoroughly test all functionality on testnet before mainnet deployment.

## Security Considerations

### Access Control

- **Owner-Only Functions**: Critical operations like authorization management and verification require contract owner privileges
- **Authorized Conservationists**: Most data entry functions require authorized conservationist status
- **Verification System**: Two-tier verification for activities and sightings prevents fraudulent data

### Data Integrity

- **Immutable Records**: All entries are permanently stored on-chain
- **Timestamp Tracking**: Block height timestamps provide verifiable chronological ordering
- **Validation**: Conservation status values are validated before acceptance
- **Parameter Validation**: Count values and other inputs are validated to prevent invalid data

### Best Practices

1. **Authorization Management**: Carefully manage who receives conservationist authorization
2. **Verification**: Implement robust off-chain verification before marking activities/sightings as verified
3. **Data Review**: Regularly audit recorded data for accuracy and completeness
4. **Reserve Management**: Keep reserve status updated to reflect current operational status
5. **Population Updates**: Regularly update species population estimates based on scientific surveys

### Limitations

- The contract owner has significant control - consider implementing multi-signature requirements for production use
- Data once written cannot be deleted, only updated or marked inactive
- No built-in token economics or incentive mechanisms
- Activity types and descriptions are free-form text - consider implementing standardized taxonomies
- No automatic alert system for critical conservation status changes

## Use Cases

### Wildlife Conservation Organizations
- Track endangered species populations across multiple reserves
- Document anti-poaching patrols and enforcement activities
- Maintain transparent records for donors and stakeholders

### National Parks & Wildlife Agencies
- Centralize data from multiple protected areas
- Coordinate between different ranger teams
- Generate verifiable reports for government oversight

### Research Institutions
- Access verified wildlife sighting data
- Track population trends over time
- Collaborate with field conservationists

### International Conservation Networks
- Share data across borders and organizations
- Standardize conservation status reporting
- Create interoperable conservation databases

## Contributing

Contributions to improve ConserveChain are welcome. Please consider:

- Adding comprehensive test coverage
- Implementing additional wildlife tracking features
- Enhancing access control mechanisms
- Developing front-end interfaces
- Creating data visualization tools

## License

This project's license should be specified by the project maintainers.

## Support & Contact

For questions, issues, or collaboration opportunities, please open an issue in the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Designed to support global conservation efforts through transparent, decentralized data management.
