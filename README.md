# Cooperative Asset Ownership Platform

A decentralized platform enabling groups to collectively own and manage expensive assets through democratic governance and fair usage allocation.

## Overview

The Cooperative Asset Ownership Platform makes expensive tools, equipment, and resources accessible to small businesses and individuals by spreading costs and risks across cooperative membership. Members can collectively own industrial equipment, vehicles, real estate, and other high-value assets while maintaining democratic control over usage and governance.

## Key Features

### Democratic Ownership
- Transferable membership shares representing ownership stakes
- Voting rights proportional to investment
- Member vetting and onboarding procedures
- Fair buy-in and exit mechanisms

### Fair Resource Allocation
- Equitable scheduling system for asset usage
- Usage privilege allocation based on shares
- Member accountability and tracking
- Damage liability protocols

### Financial Management
- Transparent maintenance cost sharing
- Usage fee calculations and distribution
- Capital improvement funding
- Share valuation adjustments based on depreciation and improvements

### Governance Systems
- Democratic voting on asset decisions
- Dispute resolution procedures
- Maintenance coordination
- Improvement proposal mechanisms

## Smart Contracts

### 1. Cooperative Membership Shares
Issues and manages transferable membership shares representing ownership stakes in cooperative assets with voting rights proportional to investment.

**Features:**
- Member buy-in and exit management
- Share issuance and transfer
- Voting rights allocation
- Share valuation tracking
- Member vetting procedures

### 2. Asset Usage and Governance
Manages fair scheduling of asset usage among members, tracks maintenance needs, and coordinates improvement decisions through democratic voting.

**Features:**
- Usage scheduling and allocation
- Maintenance tracking and cost distribution
- Democratic voting mechanisms
- Usage fee calculations
- Capital improvement coordination
- Dispute resolution

## Use Cases

- **Industrial Equipment**: Share expensive machinery like CNC machines, 3D printers, or manufacturing equipment
- **Vehicles**: Collectively own trucks, vans, or specialized vehicles for business use
- **Real Estate**: Co-own workshop spaces, storage facilities, or commercial properties
- **Agricultural Equipment**: Share tractors, harvesters, and other farming machinery
- **Professional Tools**: Access high-end photography gear, video equipment, or construction tools

## Benefits

- **Reduced Costs**: Spread the purchase price across multiple members
- **Risk Mitigation**: Share maintenance and depreciation costs
- **Democratic Control**: Every member has a voice in asset management
- **Fair Access**: Equitable usage scheduling ensures everyone benefits
- **Flexibility**: Members can join or exit based on their needs
- **Accountability**: Clear protocols for usage, maintenance, and liability

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm (for testing)
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/PalesaMabaso/cooperative-asset-ownership-platform.git

# Navigate to project directory
cd cooperative-asset-ownership-platform

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test -- tests/cooperative-membership-shares_test.ts
```

## Project Structure

```
cooperative-asset-ownership-platform/
├── contracts/
│   ├── cooperative-membership-shares.clar
│   └── asset-usage-and-governance.clar
├── tests/
│   ├── cooperative-membership-shares_test.ts
│   └── asset-usage-and-governance_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

### Creating New Contracts
```bash
clarinet contract new <contract-name>
```

### Syntax Checking
```bash
clarinet check
```

### Console Testing
```bash
clarinet console
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see LICENSE file for details

## Support

For questions, issues, or feature requests, please open an issue on GitHub.

## Acknowledgments

Built with Clarinet and Clarity smart contract language for the Stacks blockchain.
