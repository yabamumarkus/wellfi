
## Overview

WellFi is a decentralized health rewards platform built on the Stacks blockchain using Clarity smart contracts. The system incentivizes preventive care by rewarding users for completing health activities, maintaining wellness goals, and participating in health programs.

## Concept

Traditional healthcare systems focus primarily on treatment rather than prevention. WellFi aims to shift this paradigm by creating a transparent, blockchain-based rewards system that motivates individuals to take proactive steps toward better health.

## Core Features

### 1. User Registration
- Users register with their health profile
- Initial health score assignment
- Tier-based membership levels

### 2. Health Activities
- Track preventive care activities (checkups, screenings, vaccinations)
- Log wellness activities (exercise, nutrition, sleep)
- Time-stamped and immutable activity records

### 3. Rewards System
- Earn tokens for completing health activities
- Bonus rewards for consistency and milestones
- Tier-based reward multipliers

### 4. Health Score Tracking
- Dynamic health score based on activity engagement
- Score impacts reward rates
- Transparent scoring algorithm

### 5. Milestone Achievements
- Set and track personal health goals
- Unlock achievements for reaching milestones
- Additional token rewards for goal completion

### 6. Provider Verification
- Healthcare providers can verify activities
- Verified activities earn higher rewards
- Provider reputation system

## How It Works

1. **Register**: Users create a profile and receive an initial health score
2. **Complete Activities**: Log health and wellness activities
3. **Earn Rewards**: Receive WellFi tokens based on activity type and health score
4. **Level Up**: Improve health score to unlock better rewards
5. **Achieve Goals**: Complete milestones for bonus rewards

## Smart Contract Architecture

The WellFi contract manages:
- User profiles and health scores
- Activity logging and verification
- Reward calculation and distribution
- Milestone tracking
- Provider management

## Token Economics

- Activity Rewards: 10-100 tokens per activity
- Milestone Bonuses: 500-5000 tokens
- Tier Multipliers: 1.0x - 2.5x based on health score
- Provider Verification Bonus: 1.5x multiplier

## Benefits

- **For Users**: Financial incentive for healthy behavior
- **For Healthcare**: Reduced treatment costs through prevention
- **For Providers**: Increased patient engagement
- **For Society**: Healthier population, lower healthcare burden

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project
cd wellfi

# Check contracts
clarinet check

# Run tests
npm test
```

## Project Structure

```
wellfi/
├── contracts/          # Clarity smart contracts
├── tests/             # Contract tests
├── settings/          # Network configurations
├── docs/              # Documentation
├── Clarinet.toml      # Project configuration
└── package.json       # Dependencies
```

## Development

### Check Contract Syntax
```bash
clarinet check
```

### Run Tests
```bash
clarinet test
```

### Deploy
```bash
clarinet deploy
```

## Security Considerations

- All activity records are immutable
- Provider verification prevents fraud
- Reward caps prevent exploitation
- Admin functions for emergency management

## Future Enhancements

- Integration with wearable devices
- Insurance company partnerships
- Community challenges and competitions
- NFT achievement badges
- DAO governance for reward parameters

## License

MIT

## Contributing

Contributions welcome! Please submit pull requests or open issues for bugs and feature requests.

## Contact

For questions or support, please open an issue on GitHub.

---

**Disclaimer**: WellFi is for educational and incentive purposes only. It does not provide medical advice. Always consult healthcare professionals for medical decisions.
