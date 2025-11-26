# TxCostGuard 🛡️

**Smart Transaction Cost Management for Stacks Blockchain**

TxCostGuard is a decentralized cost monitoring and optimization platform designed to help Stacks users minimize transaction expenses while maintaining reliable execution. By leveraging real-time network data and intelligent cost recommendations, TxCostGuard makes blockchain interactions more economical and predictable.

## 🌟 Key Features

- **Real-Time Cost Monitoring**: Access live transaction costs across three performance tiers (slow, normal, fast)
- **Network Congestion Analytics**: Track blockchain congestion levels to optimize transaction timing
- **Customizable User Settings**: Configure cost limits and tier preferences for your wallet
- **Transaction Registry**: Register transactions with automated cost recommendations
- **Decentralized Monitor Network**: Multiple independent monitors ensure reliable cost data
- **Cost Estimation Tool**: Calculate total transaction costs before execution

## 🏗️ System Architecture

TxCostGuard operates as a Clarity smart contract on Stacks with the following architecture:

### Core Components

1. **Cost Monitoring System**: Tracks and stores transaction costs at various performance levels
2. **Network Monitor Network**: Decentralized network of cost data monitors
3. **User Configuration**: Individual user settings for cost optimization
4. **Transaction Registry**: Manages registered transactions with optimal cost suggestions

### Performance Tiers

- **Slow**: Optimal for non-urgent transactions (~1x base cost)
- **Normal**: Balanced performance and cost (~2x base cost)
- **Fast**: Maximum speed for time-sensitive transactions (~3x base cost)

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed for development
- Stacks wallet for deployment and testing
- Basic knowledge of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/PreshCHYY/txcostguard.git
cd txcostguard

# Verify contract syntax
clarinet check

# Run test suite
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## 📖 Usage Examples

### For Users

#### Check Current Costs

```clarity
(contract-call? .txcostguard fetch-current-costs)
```

#### Get Optimal Cost for Tier

```clarity
(contract-call? .txcostguard fetch-optimal-cost "normal")
```

#### Configure User Settings

```clarity
(contract-call? .txcostguard update-user-config 
  u5000000  ;; maximum cost limit
  true      ;; enable auto-optimization
  "normal"  ;; preferred tier
)
```

#### Register a Transaction

```clarity
(contract-call? .txcostguard register-transaction 
  0xdef456...  ;; transaction hash
  "slow"       ;; performance tier
)
```

### For Network Monitors

#### Become a Monitor

```clarity
(contract-call? .txcostguard register-monitor)
```

#### Submit Cost Data

```clarity
(contract-call? .txcostguard submit-cost-data
  u1000   ;; slow tier cost
  u2000   ;; normal tier cost
  u3000   ;; fast tier cost
  u75     ;; congestion level (0-100)
)
```

### For Contract Administrator

#### Modify Base Cost

```clarity
(contract-call? .txcostguard modify-base-cost u1200)
```

#### Deactivate Monitor

```clarity
(contract-call? .txcostguard deactivate-monitor 'SP5678...)
```

## 🔧 Complete API Reference

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `fetch-current-costs` | None | Cost structure | Current costs for all tiers |
| `fetch-optimal-cost` | tier: string | uint | Optimal cost for specified tier |
| `fetch-user-config` | user: principal | Config object | User configuration settings |
| `estimate-total-cost` | tier: string, complexity: uint | uint | Total estimated cost |
| `fetch-congestion-level` | None | uint | Current network congestion (0-100) |
| `verify-monitor` | address: principal | bool | Check if address is active monitor |

### Public Functions

| Function | Parameters | Access | Description |
|----------|------------|--------|-------------|
| `register-monitor` | None | Anyone | Register as cost monitor |
| `submit-cost-data` | slow, normal, fast, congestion | Monitors | Submit cost information |
| `update-user-config` | max-limit, optimize, tier | Users | Update user preferences |
| `register-transaction` | tx-hash, tier | Users | Register transaction with cost |
| `finalize-transaction` | tx-hash | Users | Mark transaction as finalized |
| `modify-base-cost` | new-cost | Admin | Update base cost parameter |
| `deactivate-monitor` | monitor | Admin | Deactivate a monitor |

## 🧪 Testing

Execute the full test suite:

```bash
clarinet test
```

Run integration tests:

```bash
clarinet integrate
```

Generate code coverage report:

```bash
clarinet test --coverage
```