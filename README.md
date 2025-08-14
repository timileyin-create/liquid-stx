# LiquidSTX Protocol

A next-generation decentralized finance protocol that enables users to unlock liquidity from their STX holdings through an over-collateralized minting system with automated risk management.

## 🌟 Overview

LiquidSTX Protocol revolutionizes DeFi lending by creating a trustless ecosystem where STX holders can maximize capital efficiency without selling their assets. Built for institutional-grade security while maintaining permissionless access, LiquidSTX bridges traditional finance stability with DeFi innovation.

### Core Features

- **Over-collateralized lending positions** with STX as backing asset
- **Dynamic synthetic asset generation** with real-time solvency monitoring
- **Autonomous position management** with configurable risk thresholds
- **Decentralized liquidation network** ensuring protocol stability
- **Multi-layered oracle price feeds** with validity checks and circuit breakers
- **Emergency pause mechanisms** for black swan events

## 🏗️ System Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   User Vaults   │    │  Price Oracles  │    │  Liquidation    │
│                 │    │                 │    │    Engine       │
│ - Collateral    │◄──►│ - Price Feeds   │◄──►│ - Risk Mgmt     │
│ - Debt          │    │ - Validity      │    │ - Position      │
│ - Risk Ratios   │    │ - Circuit       │    │   Monitoring    │
│                 │    │   Breakers      │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌─────────────────┐
                    │  Governance &   │
                    │  Risk Control   │
                    │                 │
                    │ - Parameters    │
                    │ - Emergency     │
                    │ - Authorized    │
                    │   Operators     │
                    └─────────────────┘
```

## 🔧 Contract Architecture

### Core Components

#### 1. **Vault Management System**

- Individual lending positions tracking
- Collateral and debt management
- Position health monitoring

#### 2. **Risk Management Engine**

- Multi-layered collateral ratio validation
- Dynamic liquidation thresholds
- Emergency shutdown capabilities

#### 3. **Oracle Price System**

- Authorized price feed network
- Price validity checks
- Circuit breaker mechanisms

#### 4. **Liquidation Framework**

- Authorized liquidator network
- Competitive incentive structures
- Atomic liquidation execution

#### 5. **Governance Module**

- Parameter adjustment controls
- Authorized operator management
- Emergency response system

### Key Data Structures

```clarity
;; Individual Vault Structure
{
  collateral: uint,        ;; STX deposited as backing
  debt: uint,             ;; Synthetic tokens minted
  last-fee-timestamp: uint ;; Last stability fee calculation
}

;; System Parameters
{
  minimum-collateral-ratio: uint,  ;; Safety buffer (default 150%)
  liquidation-ratio: uint,         ;; Liquidation trigger (default 120%)
  stability-fee: uint,            ;; Annual borrowing cost (default 2%)
  price: uint,                    ;; Current STX/USD price
  emergency-shutdown: bool        ;; Emergency pause state
}
```

## 📊 Data Flow

### 1. Vault Creation & Collateral Deposit

```
User → create-vault() → STX Transfer → Vault Creation/Update → Position Tracking
```

### 2. Synthetic Asset Minting

```
User → mint-stablecoin() → Collateral Validation → Risk Check → Asset Generation
```

### 3. Position Liquidation

```
Price Update → Position Monitor → Liquidation Trigger → Liquidator Execution → Collateral Transfer
```

### 4. Risk Management

```
Oracle Update → Price Validation → Position Health Check → Risk Parameter Adjustment
```

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for Clarity smart contract development
- Node.js (v16 or higher)
- NPM or Yarn package manager

### Installation

1. **Clone the repository:**

   ```bash
   git clone https://github.com/timileyin-create/liquid-stx.git
   cd liquid-stx
   ```

2. **Install dependencies:**

   ```bash
   npm install
   ```

3. **Check contract validity:**

   ```bash
   clarinet check
   ```

### Testing

Run the comprehensive test suite:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

### Contract Deployment

1. **Configure network settings:**
   - Edit `settings/Devnet.toml`, `settings/Testnet.toml`, or `settings/Mainnet.toml`

2. **Deploy to testnet:**

   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply --testnet
   ```

## 📖 Usage Examples

### Initialize Protocol

```clarity
;; Initialize with STX price (in micro-USD)
(contract-call? .liquid-stx initialize u1500000) ;; $1.50 per STX
```

### Create Vault and Deposit Collateral

```clarity
;; Deposit 1000 STX as collateral
(contract-call? .liquid-stx create-vault u1000000000)
```

### Mint Synthetic Assets

```clarity
;; Mint 500 stablecoins against collateral
(contract-call? .liquid-stx mint-stablecoin u500000000)
```

### Manage Position

```clarity
;; Repay debt
(contract-call? .liquid-stx repay-debt u100000000)

;; Withdraw excess collateral
(contract-call? .liquid-stx withdraw-collateral u200000000)
```

### Check Position Health

```clarity
;; Get vault information
(contract-call? .liquid-stx get-vault tx-sender)

;; Check collateral ratio
(contract-call? .liquid-stx get-collateral-ratio tx-sender)
```

## 🔒 Security Features

### Multi-layered Protection

- **Input Validation**: Comprehensive parameter validation and boundary checks
- **Reentrancy Protection**: Atomic operations and state clearing mechanisms
- **Oracle Security**: Multiple price feed validation and circuit breakers
- **Emergency Controls**: Immediate protocol halt capabilities

### Risk Management

- **Collateral Ratios**: Configurable minimum ratios (default 150%)
- **Liquidation Engine**: Automated position monitoring and liquidation
- **Price Stability**: Oracle price validation and sanity checks
- **Access Control**: Role-based authorization for critical functions

## ⚙️ Configuration

### System Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| Minimum Collateral Ratio | 150% | Safety buffer for vault positions |
| Liquidation Ratio | 120% | Threshold for position liquidation |
| Stability Fee | 2% | Annual borrowing cost |
| Maximum Price | $10,000 | Price feed sanity check upper bound |
| Minimum Price | $0.01 | Price feed sanity check lower bound |

### Network Configuration

The protocol supports multiple networks:

- **Devnet**: Development and testing
- **Testnet**: Pre-production testing
- **Mainnet**: Production deployment

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add comprehensive tests
5. Run the test suite
6. Submit a pull request

### Code Standards

- Follow Clarity best practices
- Include comprehensive tests
- Document all public functions
- Use descriptive variable names
- Add inline comments for complex logic

## 📄 License

This project is licensed under the [ISC License](LICENSE).
