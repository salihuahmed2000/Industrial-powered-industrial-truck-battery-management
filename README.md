# Industrial Powered Industrial Truck Battery Management

A blockchain-based warehouse operations platform for tracking forklift battery charging cycles, maintaining battery health, optimizing rotation schedules, and maximizing equipment availability.

## Overview

This smart contract system provides comprehensive battery management for industrial powered trucks (forklifts, pallet jacks, reach trucks). It tracks charging cycles, monitors battery health metrics, schedules preventive maintenance, optimizes battery rotation, and ensures maximum equipment availability for warehouse operations.

## Features

### Charging Cycle Tracking
- Record all battery charging sessions with timestamps
- Monitor charge duration and energy consumption
- Track fast charging vs. standard charging cycles
- Calculate total cycles per battery for lifecycle management

### Battery Health Monitoring
- Track battery capacity degradation over time
- Monitor voltage levels and performance metrics
- Record temperature readings during operation
- Identify batteries requiring replacement or reconditioning

### Maintenance Scheduling
- Schedule routine battery maintenance and inspections
- Track watering schedules for lead-acid batteries
- Record cleaning and terminal maintenance
- Plan battery equalization charges

### Rotation Optimization
- Implement battery rotation strategies for even wear
- Track battery assignment to specific equipment
- Optimize charging station utilization
- Reduce peak demand on electrical infrastructure

### Equipment Availability
- Monitor battery readiness for equipment operation
- Track equipment downtime due to battery issues
- Calculate fleet availability percentages
- Ensure adequate charged battery inventory

## Smart Contract Architecture

The system consists of one main contract:

### battery-management-coordinator
Coordinates all battery management operations including cycle tracking, health monitoring, maintenance scheduling, and availability optimization.

**Key Functions:**
- `register-battery`: Add new batteries to the management system
- `record-charging-cycle`: Log battery charging sessions
- `update-battery-health`: Record health metrics and capacity
- `schedule-maintenance`: Create battery maintenance schedules
- `assign-battery-to-equipment`: Track battery-equipment assignments
- `complete-maintenance`: Document completed maintenance activities
- `calculate-availability`: Compute fleet battery availability
- `get-battery-info`: Retrieve battery details and history
- `get-charging-history`: View charging cycle records

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime for development and testing
- Node.js and npm (for testing framework)

### Setup
```bash
# Clone the repository
git clone <repository-url>
cd Industrial-powered-industrial-truck-battery-management

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Usage

### Registering a Battery
```clarity
(contract-call? .battery-management-coordinator register-battery
  "BAT-001"
  "Lead-Acid"
  u48
  u1000)
```

### Recording a Charging Cycle
```clarity
(contract-call? .battery-management-coordinator record-charging-cycle
  "BAT-001"
  u480
  u85)
```

### Scheduling Maintenance
```clarity
(contract-call? .battery-management-coordinator schedule-maintenance
  "BAT-001"
  u100
  "Equalization Charge")
```

## Data Models

### Battery Record
- Battery ID
- Battery Type
- Voltage Rating
- Amp Hour Capacity
- Total Charging Cycles
- Current Health Percentage
- Last Charge Date
- Current Status
- Registration Date

### Charging Cycle
- Cycle ID
- Battery ID
- Charge Start Time
- Charge Duration (minutes)
- Final Charge Percentage
- Charging Type
- Energy Consumed
- Recorded By

### Maintenance Schedule
- Schedule ID
- Battery ID
- Maintenance Type
- Cycle Interval
- Last Completed
- Next Due Date
- Is Active

### Battery Assignment
- Assignment ID
- Battery ID
- Equipment ID
- Assignment Date
- Return Date
- Operating Hours
- Status

## Security Considerations

- Role-based access control for warehouse personnel
- Immutable charging history for compliance auditing
- Validation of battery specifications and metrics
- Secure tracking of battery assignments
- Audit trail for all maintenance activities

## Testing

The project includes comprehensive unit tests:

```bash
# Run all tests
clarinet test

# Run specific test
clarinet test tests/battery-management-coordinator_test.ts
```

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, ensuring transparency, security, and reliability in warehouse battery management operations.
