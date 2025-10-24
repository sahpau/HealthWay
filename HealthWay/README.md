# HealthWay - Decentralized Medical Records Platform

A secure, blockchain-based platform built on Stacks for managing and verifying medical records and patient data. HealthChain provides a transparent, immutable system for hospitals to register, create, and manage patient medical records while ensuring data integrity and proper authorization.

## Overview

HealthWay leverages blockchain technology to create a decentralized medical records system that:

- Ensures data immutability and transparency
- Provides secure access control through certified hospitals
- Stores medical records with IPFS integration for off-chain data##
- Maintains comprehensive audit trails through blockchain transactions
- Enables interoperability between healthcare providers

## Features

### Core Capabilities

- **Hospital Registration & Certification**: Hospitals can register on the platform and be certified by the contract owner
- **Patient Management**: Certified hospitals can register patients and link them to their facility
- **Medical Record Creation**: Create comprehensive medical records with diagnosis, treatment, and severity information
- **IPFS Integration**: Support for storing detailed medical data off-chain using IPFS hashes
- **Record Tracking**: Track all records by patient or hospital
- **Read-Only Access**: Public functions for querying hospital, patient, and record information

### Access Control

- Only certified hospitals can register patients and create medical records
- Only the contract owner can certify hospitals
- All records are automatically certified when created by authorized hospitals

## Architecture

### Technology Stack

- **Blockchain**: Stacks (Bitcoin L2)
- **Smart Contract Language**: Clarity
- **Off-Chain Storage**: IPFS (for detailed medical documents)
- **Data Structure**: Maps and data variables for efficient querying

### System Components

1. **Hospitals**: Healthcare providers registered and certified on the platform
2. **Patients**: Individuals registered by hospitals with unique patient IDs
3. **Medical Records**: Individual health records linked to patients and hospitals
4. **Storage Maps**: Efficient indexing of records by patient and hospital

## Getting Started

### Prerequisites

- Stacks wallet (e.g., Hiro Wallet, Xverse)
- Clarinet CLI for local development and testing
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/healthchain.git
cd healthchain
```

2. Install Clarinet:
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.0.0/clarinet-linux-x64.tar.gz | tar xz
```

3. Initialize the project:
```bash
clarinet integrate
```

### Deployment

1. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

2. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Smart Contract Functions

### Public Functions

#### `register-hospital`
Register a new hospital on the platform.

**Parameters:**
- `facility-name` (string-ascii 100): Name of the healthcare facility
- `license-number` (string-ascii 50): Official license number

**Returns:** `(ok true)` on success

**Example:**
```clarity
(contract-call? .healthchain register-hospital "General Hospital" "LIC-2024-001")
```

#### `certify-hospital`
Certify a registered hospital (owner only).

**Parameters:**
- `hospital` (principal): Address of the hospital to certify

**Returns:** `(ok true)` on success

**Access:** Contract owner only

#### `register-patient`
Register a patient (certified hospitals only).

**Parameters:**
- `patient` (principal): Patient's blockchain address
- `full-name` (string-ascii 100): Patient's full name
- `patient-id` (string-ascii 50): Unique patient identifier

**Returns:** `(ok true)` on success

**Access:** Certified hospitals only

#### `create-medical-record`
Create a new medical record for a patient.

**Parameters:**
- `patient` (principal): Patient's address
- `record-type` (string-ascii 50): Type of medical record (e.g., "Consultation", "Surgery")
- `diagnosis` (string-ascii 100): Medical diagnosis
- `treatment` (string-ascii 100): Treatment provided
- `discharge-date` (uint): Discharge date (block height)
- `severity` (string-ascii 10): Severity level (e.g., "High", "Medium", "Low")
- `ipfs-hash` (string-ascii 100): IPFS hash for detailed records

**Returns:** `(ok record-id)` on success

**Access:** Certified hospitals only

### Read-Only Functions

#### `get-hospital`
Retrieve hospital information.

**Parameters:**
- `hospital` (principal): Hospital address

**Returns:** Hospital details or none

#### `get-patient`
Retrieve patient information.

**Parameters:**
- `patient` (principal): Patient address

**Returns:** Patient details or none

#### `get-medical-record`
Retrieve a specific medical record.

**Parameters:**
- `record-id` (uint): Record identifier

**Returns:** Medical record details or none

#### `get-patient-records`
Get all record IDs for a patient.

**Parameters:**
- `patient` (principal): Patient address

**Returns:** List of record IDs

#### `get-hospital-records`
Get all record IDs created by a hospital.

**Parameters:**
- `hospital` (principal): Hospital address

**Returns:** List of record IDs

#### `check-hospital-certified`
Check if a hospital is certified.

**Parameters:**
- `hospital` (principal): Hospital address

**Returns:** `(ok true)` if certified, `(ok false)` otherwise

#### `get-hospital-count`, `get-record-count`, `get-patient-count`
Get total counts of hospitals, records, and patients.

**Returns:** Count as uint

## Data Structures

### Hospital Map
```clarity
{
  facility-name: (string-ascii 100),
  license-number: (string-ascii 50),
  certified: bool,
  registered-at: uint
}
```

### Patient Map
```clarity
{
  full-name: (string-ascii 100),
  patient-id: (string-ascii 50),
  primary-hospital: principal,
  registered-at: uint
}
```

### Medical Record Map
```clarity
{
  patient: principal,
  hospital: principal,
  record-type: (string-ascii 50),
  diagnosis: (string-ascii 100),
  treatment: (string-ascii 100),
  visit-date: uint,
  discharge-date: uint,
  severity: (string-ascii 10),
  certified: bool,
  ipfs-hash: (string-ascii 100)
}
```

## Usage Examples

### Complete Workflow

```clarity
;; 1. Hospital Registration
(contract-call? .healthchain register-hospital "City Medical Center" "CMC-2024-456")

;; 2. Hospital Certification (by owner)
(contract-call? .healthchain certify-hospital 'ST1HOSPITAL123...)

;; 3. Patient Registration
(contract-call? .healthchain register-patient 
  'ST1PATIENT456...
  "John Doe"
  "PAT-2024-789")

;; 4. Create Medical Record
(contract-call? .healthchain create-medical-record
  'ST1PATIENT456...
  "Emergency Visit"
  "Acute appendicitis"
  "Appendectomy performed"
  u1000500  ;; discharge date
  "High"
  "QmXxxx...")  ;; IPFS hash

;; 5. Query Patient Records
(contract-call? .healthchain get-patient-records 'ST1PATIENT456...)

;; 6. Retrieve Specific Record
(contract-call? .healthchain get-medical-record u1)
```

## Security Considerations

### Access Control
- **Hospital Certification**: Only the contract owner can certify hospitals, preventing unauthorized medical providers
- **Record Creation**: Only certified hospitals can create records, ensuring data quality
- **Patient Registration**: Only certified hospitals can register patients

### Data Privacy
- Sensitive medical data should be stored off-chain (IPFS)
- On-chain data should be limited to metadata and hashes
- Consider implementing patient consent mechanisms for record access
- Future versions should include patient-controlled access permissions

### Best Practices
- Always verify hospital certification before trusting records
- Implement off-chain encryption for IPFS-stored documents
- Regularly audit hospital certifications
- Monitor for suspicious activity patterns
- Consider implementing multi-signature requirements for sensitive operations

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Operation restricted to contract owner |
| u101 | `err-not-authorized` | Caller not authorized for this action |
| u102 | `err-hospital-exists` | Hospital already registered |
| u103 | `err-hospital-not-found` | Hospital not found in registry |
| u104 | `err-patient-not-found` | Patient not found in registry |
| u105 | `err-record-exists` | Medical record already exists |
| u106 | `err-record-not-found` | Medical record not found |
| u107 | `err-invalid-status` | Invalid status provided |
| u108 | `err-already-certified` | Hospital already certified |
| u109 | `err-not-hospital` | Caller is not a certified hospital |

## Limitations

- **Storage Limits**: Patient records limited to 100 entries, hospital records to 1,000 entries
- **String Lengths**: Fixed maximum lengths for names, IDs, and other text fields
- **No Record Updates**: Records are immutable once created (by design for audit integrity)
- **No Patient Consent**: Current version doesn't include patient access control
- **Single Primary Hospital**: Patients can only have one primary hospital

## Future Enhancements

- [ ] Patient-controlled access permissions
- [ ] Record amendment system with audit trail
- [ ] Inter-hospital record sharing protocols
- [ ] Emergency access override mechanisms
- [ ] Integration with health insurance systems
- [ ] Laboratory and pharmacy integration
- [ ] Telemedicine record support
- [ ] Multi-signature requirements for sensitive operations
- [ ] Record expiration and archival system
- [ ] Patient consent management
- [ ] Analytics and reporting dashboard

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for new functionality
4. Ensure all tests pass (`clarinet test`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### Development Guidelines

- Follow Clarity best practices
- Add comprehensive tests for new functions
- Update documentation for any API changes
- Ensure backward compatibility
- Add error handling for edge cases

## Testing

Run the test suite:
```bash
clarinet test
```

Run specific test:
```bash
clarinet test tests/healthchain_test.ts
```