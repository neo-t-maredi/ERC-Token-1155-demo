# ERC-1155 Multi-Token

A basic ERC-1155 implementation built from scratch using Foundry. The multi-token standard - handles both fungible and non-fungible tokens in one contract.

## What I Built

- Full ERC-1155 implementation (no OpenZeppelin)
- Single and batch minting
- Single and batch transfers
- Operator approvals
- Burn functionality
- Foundry test suite
- Deployment script

## Tech Stack

- Solidity 0.8.19
- Foundry (Forge, Cast, Anvil)

## The Token Trilogy

| Feature | ERC-20 | ERC-721 | ERC-1155 |
|---------|--------|---------|----------|
| Token types | 1 fungible | Many unique NFTs | Both in one contract |
| Balance | `balanceOf(address)` | `balanceOf(address)` | `balanceOf(address, id)` |
| Batch ops | No | No | Yes! |
| Gas efficiency | Single token | Single token | Optimized for multiple |

## Usage

### Build
```bash
forge build
```

### Test
```bash
forge test
```

### Deploy (Local)
```bash
# Terminal 1
anvil

# Terminal 2
forge script script/Deploy.s.sol:DeployScript --rpc-url http://127.0.0.1:8545 --private-key <ANVIL_PRIVATE_KEY> --broadcast
```

### Interact
```bash
# Mint fungible tokens (1000 gold coins, token ID 1)
cast send <CONTRACT> "mint(address,uint256,uint256)" <WALLET> 1 1000 --rpc-url http://localhost:8545 --private-key <KEY>

# Mint NFT (1 legendary sword, token ID 100)
cast send <CONTRACT> "mint(address,uint256,uint256)" <WALLET> 100 1 --rpc-url http://localhost:8545 --private-key <KEY>

# Check balance
cast call <CONTRACT> "balanceOf(address,uint256)" <WALLET> 1 --rpc-url http://localhost:8545
```

## Use Cases

- **Gaming**: Gold coins (fungible) + unique weapons (NFT) in one contract
- **Ticketing**: General admission (fungible) + VIP seats (NFT)
- **DeFi**: Multiple token types with batch transfers for gas savings

## Lessons Learned

- ERC-1155 combines the best of ERC-20 and ERC-721
- Batch operations save gas when moving multiple tokens
- Token ID determines if it's fungible (mint many) or NFT (mint 1)
- One contract to rule them all