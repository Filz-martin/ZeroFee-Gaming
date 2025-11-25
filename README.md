# ZeroFee Gaming Smart Contract

A gasless gaming smart contract built on the Stacks blockchain using Clarity, enabling players to start playing blockchain games immediately without purchasing gas tokens first.

## 🎮 Overview

ZeroFee Gaming removes the barrier of entry for blockchain gaming by allowing players to make in-game moves and record wins without paying gas fees upfront. Players only pay gas when claiming their accumulated rewards, making blockchain gaming as accessible as traditional gaming.

## ✨ Features

- **Gasless Gameplay**: Make moves and play games without paying transaction fees
- **Reward Accumulation**: Earn rewards for wins that accumulate in your account
- **Multi-Game Support**: Contract supports multiple games with different reward structures
- **Player Statistics**: Track moves, wins, and rewards for each player
- **Secure Reward Pool**: Contract owner manages a funded pool for reward distribution
- **Game Management**: Activate or deactivate games as needed

## 🏗️ Architecture

### Data Structures

**Games Map**
```clarity
{
    name: string-ascii 50,
    creator: principal,
    reward-per-win: uint,
    active: bool
}
```

**Player Stats Map**
```clarity
{
    moves: uint,
    wins: uint,
    last-claim: uint
}
```

**Player Rewards Map**
```clarity
principal -> uint (accumulated rewards)
```

## 📋 Functions

### Read-Only Functions

#### `get-game`
```clarity
(get-game (game-id uint))
```
Returns game details for a specific game ID.

#### `get-player-stats`
```clarity
(get-player-stats (player principal) (game-id uint))
```
Returns statistics for a specific player in a specific game.

#### `get-player-rewards`
```clarity
(get-player-rewards (player principal))
```
Returns total accumulated rewards for a player across all games.

#### `get-total-rewards-pool`
```clarity
(get-total-rewards-pool)
```
Returns the total STX available in the rewards pool.

### Public Functions

#### `create-game`
```clarity
(create-game (name (string-ascii 50)) (reward-per-win uint))
```
**Access**: Contract owner only  
**Purpose**: Create a new game with specified name and reward amount per win.

**Example**:
```clarity
(contract-call? .zerofee-gaming create-game "Puzzle Master" u1000000)
```

#### `make-move`
```clarity
(make-move (game-id uint))
```
**Access**: Any player  
**Purpose**: Record a move in a game (gasless for player).

**Example**:
```clarity
(contract-call? .zerofee-gaming make-move u1)
```

#### `record-win`
```clarity
(record-win (game-id uint))
```
**Access**: Any player  
**Purpose**: Record a win and accumulate rewards (gasless for player).

**Example**:
```clarity
(contract-call? .zerofee-gaming record-win u1)
```

#### `claim-rewards`
```clarity
(claim-rewards)
```
**Access**: Any player with accumulated rewards  
**Purpose**: Claim all accumulated rewards (requires gas fee).

**Example**:
```clarity
(contract-call? .zerofee-gaming claim-rewards)
```

#### `fund-rewards-pool`
```clarity
(fund-rewards-pool (amount uint))
```
**Access**: Contract owner only  
**Purpose**: Add STX to the rewards pool.

**Example**:
```clarity
(contract-call? .zerofee-gaming fund-rewards-pool u100000000)
```

#### `toggle-game-status`
```clarity
(toggle-game-status (game-id uint))
```
**Access**: Contract owner only  
**Purpose**: Activate or deactivate a game.

**Example**:
```clarity
(contract-call? .zerofee-gaming toggle-game-status u1)
```

## 🚀 Getting Started

### Prerequisites

- Stacks blockchain node or access to Stacks testnet/mainnet
- Clarity CLI or Clarinet for testing and deployment
- STX tokens for initial contract deployment and reward pool funding

### Installation

1. **Clone or download the contract**:
```bash
# Save the contract as zerofee-gaming.clar
```

2. **Test the contract locally**:
```bash
clarinet test
```

3. **Deploy to testnet**:
```bash
clarinet deploy --testnet
```

### Initial Setup

1. **Deploy the contract** (requires gas fee for deployment)

2. **Fund the rewards pool**:
```clarity
(contract-call? .zerofee-gaming fund-rewards-pool u100000000) ;; 100 STX
```

3. **Create your first game**:
```clarity
(contract-call? .zerofee-gaming create-game "Crypto Quest" u500000) ;; 0.5 STX per win
```

## 💡 Usage Example

### For Game Players

1. **Make moves** (no gas required):
```clarity
(contract-call? .zerofee-gaming make-move u1)
(contract-call? .zerofee-gaming make-move u1)
(contract-call? .zerofee-gaming make-move u1)
```

2. **Record wins** (no gas required):
```clarity
(contract-call? .zerofee-gaming record-win u1)
(contract-call? .zerofee-gaming record-win u1)
```

3. **Check accumulated rewards**:
```clarity
(contract-call? .zerofee-gaming get-player-rewards tx-sender)
;; Returns: u1000000 (1 STX from 2 wins at 0.5 STX each)
```

4. **Claim rewards** (one gas fee):
```clarity
(contract-call? .zerofee-gaming claim-rewards)
;; Receives 1 STX minus gas fee
```

### For Game Owners

1. **Monitor rewards pool**:
```clarity
(contract-call? .zerofee-gaming get-total-rewards-pool)
```

2. **Add more funds when needed**:
```clarity
(contract-call? .zerofee-gaming fund-rewards-pool u50000000)
```

3. **Pause a game if needed**:
```clarity
(contract-call? .zerofee-gaming toggle-game-status u1)
```

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-not-authorized` | Caller is not authorized for this action |
| u101 | `err-invalid-game` | Game ID does not exist |
| u102 | `err-insufficient-rewards` | Not enough rewards to claim |
| u103 | `err-already-claimed` | Rewards already claimed |
| u104 | `err-game-not-active` | Game is currently inactive |

## 🔒 Security Considerations

1. **Owner Privileges**: Only the contract owner can create games, fund the pool, and toggle game status
2. **Reward Pool Management**: Ensure sufficient STX in the pool to cover player rewards
3. **Gas Sponsorship**: In production, implement a relay/sponsor mechanism for truly gasless transactions
4. **Validation**: Consider adding additional validation for win conditions in production
5. **Rate Limiting**: May want to add cooldowns or rate limits on moves/wins to prevent abuse

## 🛠️ Development Roadmap

- [ ] Add game-specific leaderboards
- [ ] Implement time-based challenges
- [ ] Add tournament functionality
- [ ] Create multiplayer game support
- [ ] Integrate with Stacks NFTs for game assets
- [ ] Add meta-transaction support for complete gasless experience
