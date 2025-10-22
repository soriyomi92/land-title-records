# Land Title Records

A blockchain-based system for county recorders to maintain property ownership history and transfer documentation with fraud prevention mechanisms.

## Overview

The Land Title Records system provides county recorders with a secure, immutable platform for tracking property ownership, title transfers, and ownership history. This smart contract solution leverages blockchain technology to prevent title fraud and maintain a clear, verifiable chain of ownership.

## Real-Life Use Case

County recorders maintain property title records that are essential for real estate transactions. This system provides blockchain security against title fraud and ensures clear ownership history for:

- **County Recorders** to maintain official property records
- **Property Owners** to prove ownership with immutable records
- **Title Companies** to verify ownership history during transactions
- **Real Estate Professionals** to conduct due diligence
- **Legal Professionals** to resolve ownership disputes

## Features

- **Title Recording**: Register and record property titles with complete ownership details
- **Ownership History Tracking**: Maintain complete chain of title for each property
- **Fraud Prevention**: Blockchain immutability prevents title fraud and forgery
- **Transfer Documentation**: Record property transfers with full documentation
- **Lien Management**: Track liens, mortgages, and encumbrances
- **Public Access**: Transparent property ownership information

## Smart Contract

### title-recorder

The main smart contract that manages all title and ownership operations:

- Record new property titles
- Transfer ownership with verification
- Track complete ownership history
- Manage liens and encumbrances
- Verify title authenticity
- Prevent fraudulent transfers

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/soriyomi92/land-title-records.git

# Navigate to project directory
cd land-title-records

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Functions

### Public Functions

- `register-property`: Register new property with title information
- `record-title`: Record official property title (recorder only)
- `transfer-ownership`: Transfer property to new owner with documentation
- `record-lien`: Record lien or encumbrance on property
- `release-lien`: Release lien when satisfied
- `authorize-recorder`: Add authorized county recorder (admin only)

### Read-Only Functions

- `get-property-info`: Retrieve property details
- `get-current-owner`: Get current property owner
- `get-ownership-history`: Retrieve complete chain of title
- `verify-title`: Verify title authenticity and validity
- `get-liens`: Retrieve all liens on property
- `check-clear-title`: Verify if property has clear title

## Data Structures

- **Property Records**: Parcel ID, address, legal description, assessed value
- **Title Records**: Title number, recording date, recorder, owner information
- **Ownership History**: Complete transfer chain with dates and documentation
- **Lien Records**: Lien type, amount, lienholder, filing date, release date

## Security Considerations

- Only authorized county recorders can record titles
- Ownership transfers require proper authentication
- Title records are immutable once recorded
- Blockchain verification prevents fraud
- Complete audit trail for all transactions

## Testing

```bash
npm test
```

## Deployment

### Testnet

```bash
clarinet deployments apply -p testnet
```

### Mainnet

```bash
clarinet deployments apply -p mainnet
```

## License

MIT License

## Roadmap

- [ ] Integration with county recording systems
- [ ] Automated title search functionality
- [ ] Digital signature verification
- [ ] Multi-jurisdiction support
- [ ] Title insurance integration

---

**Built with Clarity on Stacks blockchain**
