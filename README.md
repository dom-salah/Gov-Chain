# Gov Chain - Citizen Engagement Smart Contract

A decentralized governance platform built on the Stacks blockchain that enables citizen participation in policy-making through engagement scoring and transparent impact tracking.

## 🏛️ Overview

Gov Chain is a smart contract designed to revolutionize civic engagement by gamifying citizen participation in governance processes. Citizens can create policies, vote on proposals, engage in discussions, and earn engagement scores based on their participation level.

## ✨ Key Features

### 🎯 Citizen Engagement System
- **Scoring Mechanism**: Earn points for various civic activities
- **Level System**: Progress from Newcomer to Expert based on engagement
- **Activity Tracking**: Transparent record of all citizen participation

### 📋 Policy Management
- **Democratic Proposals**: Any citizen can create policy proposals
- **Transparent Voting**: Public voting with real-time results
- **Impact Tracking**: Monitor policy outcomes and community engagement
- **Discussion Forums**: Comment and engage on policy proposals

### 🏆 Gamification Elements
- **Engagement Rewards**: Points for creating, voting, and commenting
- **Achievement Levels**: Recognition for active participants
- **Community Impact**: Bonus rewards for successful policy proposals

## 🔧 Technical Specifications

### Contract Details
- **Blockchain**: Stacks (STX)
- **Language**: Clarity
- **Version**: 1.0.0
- **License**: MIT

### Data Structures

#### Citizen Scores
```clarity
{
  total-score: uint,
  policies-engaged: uint,
  last-activity: uint
}
```

#### Policy Data
```clarity
{
  title: (string-ascii 100),
  description: (string-ascii 500),
  creator: principal,
  votes-for: uint,
  votes-against: uint,
  total-engagement: uint,
  status: (string-ascii 20),
  created-at: uint,
  voting-end: uint
}
```

## 🎮 Scoring System

| Activity | Points Awarded | Description |
|----------|----------------|-------------|
| Create Policy | 50 points | Proposing a new policy for community vote |
| Vote on Policy | 20 points | Participating in democratic voting |
| Comment on Policy | 10 points | Engaging in policy discussions |
| Policy Passes | 100 bonus | Additional reward for policy creators |

## 📊 Citizen Levels

| Level | Score Requirement | Description |
|-------|------------------|-------------|
| Newcomer | 0-49 points | Just getting started |
| Beginner | 50-199 points | Regular participant |
| Intermediate | 200-499 points | Active community member |
| Advanced | 500-999 points | Highly engaged citizen |
| Expert | 1000+ points | Community leader |

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for testing

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-repo/gov-chain
cd gov-chain
```

2. Initialize Clarinet project:
```bash
clarinet new gov-chain
cd gov-chain
```

3. Add the contract:
```bash
# Copy Gov-Chain.clar to contracts/ directory
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
npm install
npm test
```

## 📋 Contract Functions

### Public Functions

#### Policy Management
- `create-policy(title, description, voting-duration)` - Create a new policy proposal
- `vote-on-policy(policy-id, vote-for)` - Cast a vote on a policy
- `comment-on-policy(policy-id, content)` - Add a comment to a policy
- `close-policy-voting(policy-id)` - Finalize voting and determine outcome

#### Administration
- `set-platform-status(active)` - Enable/disable the platform (admin only)

### Read-Only Functions

#### Data Retrieval
- `get-policy(policy-id)` - Retrieve policy details
- `get-citizen-score(citizen)` - Get citizen's engagement metrics
- `get-citizen-vote(citizen, policy-id)` - Check how a citizen voted
- `get-policy-comment(policy-id, comment-id)` - Retrieve specific comment
- `get-policy-comment-count(policy-id)` - Get total comments for a policy

#### Analytics
- `get-policy-metrics(policy-id)` - Comprehensive policy analytics
- `get-citizen-level(citizen)` - Get citizen's engagement level
- `is-platform-active()` - Check platform status

## 🔒 Security Features

- **Authorization Controls**: Admin-only functions protected
- **Vote Validation**: Prevents double voting and validates timing
- **Input Sanitization**: All user inputs validated
- **Access Control**: Proper permission checks throughout

## 🧪 Testing

### Unit Tests
Run the test suite to verify contract functionality:

```bash
clarinet test
```

### Integration Tests
Test contract interactions:

```bash
npm run test:integration
```

### Local Development
Start local blockchain for testing:

```bash
clarinet integrate
```

## 📊 Usage Examples

### Creating a Policy
```javascript
// Example policy creation
const policyData = {
  title: "Increase Public Transportation Budget",
  description: "Proposal to allocate additional funding for public transit infrastructure improvements.",
  votingDuration: 1000 // blocks
};
```

### Voting on a Policy
```javascript
// Vote in favor of policy ID 1
const vote = {
  policyId: 1,
  voteFor: true
};
```

### Checking Engagement Score
```javascript
// Get citizen engagement metrics
const citizenMetrics = await contract.getCitizenScore(principalAddress);
console.log(`Total Score: ${citizenMetrics.totalScore}`);
console.log(`Level: ${citizenMetrics.level}`);
```

## 🤝 Contributing

We welcome contributions to Gov Chain! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Clarity best practices
- Add comprehensive tests for new features
- Update documentation for any API changes
- Ensure all tests pass before submitting PR

## 🗺️ Roadmap

### Phase 1 (Current)
- ✅ Basic policy creation and voting
- ✅ Citizen engagement scoring
- ✅ Comment system
- ✅ Policy impact tracking

### Phase 2 (Planned)
- 🔄 Multi-signature policy approval
- 🔄 Delegation system
- 🔄 Advanced analytics dashboard
- 🔄 Mobile app integration

### Phase 3 (Future)
- 📅 Cross-chain governance
- 📅 AI-powered policy impact prediction
- 📅 Integration with real government systems
- 📅 Token-based incentive system
