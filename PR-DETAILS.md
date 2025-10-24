## Overview

This PR introduces a complete cooperative asset ownership platform built on Clarity smart contracts. The system enables groups to collectively own and manage expensive assets through democratic governance and fair usage allocation.

## What's Changed

### New Contracts

#### 1. Cooperative Membership Shares (`cooperative-membership-shares.clar`)
A comprehensive contract managing membership shares with voting rights proportional to investment.

**Key Features:**
- Member application and vetting process
- Share issuance and transfer mechanisms
- Voting power allocation based on shares
- Member buy-in and exit procedures
- Share valuation tracking
- Cooperative treasury management

**Public Functions:**
- `request-membership` - Apply for cooperative membership
- `approve-membership` / `reject-membership` - Admin functions for vetting
- `transfer-shares` - Transfer shares between members
- `request-exit` / `approve-exit` - Managed exit process
- `update-share-price` - Adjust share valuations
- `set-share-limits` - Configure minimum/maximum shares

#### 2. Asset Usage and Governance (`asset-usage-and-governance.clar`)
Manages fair scheduling, maintenance tracking, and democratic decision-making for cooperative assets.

**Key Features:**
- Usage booking and scheduling system
- Automated fee collection and maintenance fund
- Maintenance issue reporting and resolution
- Democratic proposal system with weighted voting
- Member usage statistics and accountability
- Damage incident tracking

**Public Functions:**
- `book-usage` - Schedule asset usage with automatic fee payment
- `complete-booking` - Mark usage session as complete
- `report-maintenance` - Log maintenance issues with cost estimates
- `resolve-maintenance` - Process maintenance from fund
- `create-proposal` - Submit proposals for cooperative decisions
- `vote-on-proposal` - Cast votes with proportional weight
- `execute-proposal` - Finalize approved proposals
- `record-damage-incident` - Track member accountability

### Technical Implementation

**Smart Contract Architecture:**
- No cross-contract calls or trait dependencies (standalone contracts)
- Clean separation of concerns between membership and governance
- Comprehensive error handling with descriptive error codes
- Read-only functions for transparent state queries
- Gas-efficient data structures using maps and variables

**Data Models:**
- Member records with share ownership and voting power
- Booking system with time slots and usage tracking
- Maintenance records with cost allocation
- Proposal system with voting mechanics
- Transfer and exit request tracking

### Use Cases

This platform enables cooperative ownership of:
- Industrial equipment (CNC machines, 3D printers)
- Vehicles (trucks, vans, specialized transport)
- Real estate (workshops, storage facilities)
- Agricultural machinery (tractors, harvesters)
- Professional tools (photography, video, construction equipment)

## Testing

Both contracts have passed syntax validation via `clarinet check` with:
- 284 lines in cooperative-membership-shares.clar
- 335 lines in asset-usage-and-governance.clar
- Clean Clarity syntax throughout
- Proper error handling and assertions

## Configuration

The project includes:
- Complete Clarinet.toml configuration
- Development, Testnet, and Mainnet settings
- TypeScript test scaffolding
- Package.json with testing dependencies

## Benefits

- **Reduced Costs**: Spreads purchase price across multiple members
- **Risk Mitigation**: Shares maintenance and depreciation
- **Democratic Control**: Proportional voting rights ensure fair governance
- **Fair Access**: Equitable scheduling prevents monopolization
- **Transparency**: All decisions and usage tracked on-chain
- **Accountability**: Damage tracking and usage statistics

## Documentation

Comprehensive README.md included with:
- System overview and architecture
- Feature descriptions
- Installation and setup instructions
- Testing guidelines
- Use case examples
