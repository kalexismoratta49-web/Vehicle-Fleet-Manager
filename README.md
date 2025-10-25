# Vehicle Fleet Manager

A blockchain-based vehicle fleet management system built on the Stacks blockchain using Clarity smart contracts. This decentralized application enables comprehensive car maintenance tracking, fuel economy analysis, and insurance management for vehicle owners and fleet operators.

## Overview

The Vehicle Fleet Manager system provides a transparent and immutable solution for tracking vehicle maintenance, analyzing fuel efficiency, and managing insurance records. By leveraging blockchain technology, it ensures data integrity, automated cost analysis, and efficient fleet operations.

## System Architecture

### Core Contracts

#### 1. Maintenance Logger
Manages vehicle maintenance and service records:
- **Service History**: Complete maintenance record tracking with timestamps
- **Mileage Tracking**: Odometer readings and distance monitoring
- **Recall Monitoring**: Track manufacturer recalls and service bulletins
- **Document Storage**: Store service receipts and inspection certificates

#### 2. Efficiency Analyzer
Handles fuel economy and financial analytics:
- **Fuel Consumption**: Track fuel purchases and calculate MPG/efficiency
- **Cost Analysis**: Monitor maintenance costs, fuel expenses, and total ownership cost
- **Route Optimization**: Analyze routes for efficiency improvements
- **Resale Valuation**: Calculate vehicle value based on maintenance history

## Features

### Maintenance Management
- Digital service record creation
- Scheduled maintenance reminders
- Service provider tracking
- Parts and labor cost recording
- Warranty management
- Vehicle health scoring

### Fuel Economy Analysis
- Fuel purchase tracking
- MPG calculation
- Fuel cost per mile
- Efficiency trending
- Comparative analysis
- Carbon footprint tracking

### Cost Management
- Maintenance expense tracking
- Fuel cost monitoring
- Insurance premium records
- Depreciation calculation
- Total cost of ownership
- Budget planning tools

### Insurance & Compliance
- Insurance policy tracking
- Claim history
- Registration management
- Inspection records
- Recall compliance

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Smart Contract Design

### Data Structures

**Maintenance Logger:**
- Service records
- Mileage logs
- Recall notices
- Document references
- Service provider directory

**Efficiency Analyzer:**
- Fuel transaction records
- Cost breakdowns
- Route data
- Valuation metrics
- Performance analytics

### Security Features

- Vehicle ownership verification
- Authorized service provider access
- Data immutability
- Privacy controls
- Audit trail maintenance

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js (v16 or higher)
- Git

### Installation

```bash
git clone https://github.com/kalexismoratta49-web/Vehicle-Fleet-Manager.git
cd Vehicle-Fleet-Manager
npm install
```

### Running Tests

```bash
clarinet test
```

### Checking Contract Syntax

```bash
clarinet check
```

### Deployment

```bash
clarinet deploy
```

## Usage Examples

### Recording a Service
```clarity
(contract-call? .maintenance-logger record-service
  vehicle-id
  service-type
  mileage
  cost
  service-provider)
```

### Logging Fuel Purchase
```clarity
(contract-call? .efficiency-analyzer log-fuel-purchase
  vehicle-id
  gallons
  cost
  mileage)
```

### Checking Vehicle History
```clarity
(contract-call? .maintenance-logger get-service-history vehicle-id)
```

## Contract Functions

### Maintenance Logger
- `register-vehicle`: Add new vehicle to system
- `record-service`: Log maintenance service
- `update-mileage`: Record odometer reading
- `add-recall`: Register manufacturer recall
- `store-document`: Save service document reference
- `authorize-provider`: Add service provider access

### Efficiency Analyzer
- `log-fuel-purchase`: Record fuel transaction
- `calculate-mpg`: Compute fuel efficiency
- `record-expense`: Log vehicle-related costs
- `analyze-route`: Store route efficiency data
- `estimate-value`: Calculate resale value
- `generate-report`: Create cost analysis report

## Data Privacy

Vehicle data is stored on-chain with appropriate access controls. Sensitive information is hashed where necessary, and only authorized parties (vehicle owner, designated service providers) can access specific records.

## Roadmap

- [ ] Multi-vehicle fleet support
- [ ] Automated maintenance scheduling
- [ ] Service provider marketplace integration
- [ ] Mobile application
- [ ] Real-time alerts and notifications
- [ ] Insurance claim automation
- [ ] Route optimization AI
- [ ] Carbon credit tracking

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

MIT License - see LICENSE file for details

## Support

For support and questions, please open an issue on GitHub or contact the development team.

## Acknowledgments

Built with Clarity on Stacks blockchain, providing secure and transparent vehicle management for the digital age.
