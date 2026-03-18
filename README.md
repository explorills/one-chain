# ONE Chain

EVM-compatible blockchain purpose-built for the [EXPL.ONE](https://expl.one) ecosystem. Forked from [go-ethereum](https://github.com/ethereum/go-ethereum) (Geth) with custom consensus, gas-free transactions, and permissioned contract deployment.

## Overview

ONE Chain is the economic backbone of the ONE ecosystem — an independent, self-sovereign network designed to power community transactions, ecosystem project deployment, and decentralized infrastructure. It is not a general-purpose L1. It exists exclusively to serve the ONE ecosystem and its stakeholders.

### Key Specifications

| Parameter | Value |
|---|---|
| Chain ID | `311801` |
| Consensus | Proof of Authority (Clique) |
| Block Time | 3 seconds |
| Gas Model | Gas-free (zero base fee) |
| Contract Deployment | Permissioned (whitelist enforced at EVM level) |
| Native Currency | EXPL |
| Token Standards | ERC-20, ERC-721, ERC-1155 |
| EVM Compatibility | Full (Shanghai + Cancun EIPs from genesis) |

### Design Principles

- **Closed ecosystem** — no bridges, no external tokens, no cross-chain complexity
- **Gas-free** — node operators are incentivized through EXPL NET daily distribution, not transaction fees
- **Permissioned deployment** — contracts deploy only through approved channels (ONE Ventures)
- **Full EVM compatibility** — standard tooling (MetaMask, Foundry, Hardhat, ethers.js) works out of the box

## Prerequisites

- **Go** 1.22 or later — [install](https://go.dev/dl/)
- **Git** 2.x+

## Build

```bash
git clone https://github.com/explorills/one-chain.git
cd one-chain
go build -o build/bin/one-node ./cmd/geth
```

The compiled binary is located at `build/bin/one-node`.

Alternatively, use the Makefile:

```bash
make geth
```

## Quick Start — Local Testnet

The setup script handles account creation, genesis generation, and chain initialization in one step:

```bash
bash scripts/setup-testnet.sh
```

This will:
1. Build the `one-node` binary
2. Create a validator account (you set the password)
3. Generate a genesis block with your validator as the sole authority
4. Initialize the chain database

After setup, start the node:

```bash
./build/bin/one-node \
  --datadir ~/.one-chain \
  --networkid 311801 \
  --mine \
  --miner.etherbase <YOUR_VALIDATOR_ADDRESS> \
  --unlock <YOUR_VALIDATOR_ADDRESS> \
  --allow-insecure-unlock \
  --http \
  --http.addr 0.0.0.0 \
  --http.port 8545 \
  --http.api eth,net,web3,txpool,clique \
  --http.corsdomain '*' \
  --nodiscover
```

## Connect MetaMask

| Field | Value |
|---|---|
| Network Name | ONE Network |
| RPC URL | `http://localhost:8545` |
| Chain ID | `311801` |
| Currency Symbol | EXPL |
| Block Explorer | — (coming soon) |

## Architecture

```
one-chain/
├── cmd/geth/            # Node binary entry point
├── consensus/clique/    # PoA consensus engine
├── core/                # Block processing, state transitions
│   └── vm/              # EVM execution (includes permissioned deployment)
├── eth/                 # Ethereum protocol handling
├── p2p/                 # Peer-to-peer networking
├── params/              # Chain configuration
│   ├── config.go        # ONE Chain config (chain ID, PoA, EIPs)
│   └── one_config.go    # Deployer whitelist, rate limits, ONE-specific constants
├── scripts/
│   └── setup-testnet.sh # Local testnet bootstrap
└── genesis-one.json     # Genesis block template
```

### Permissioned Deployment

Contract creation is gated at the EVM level. Only addresses present in the deployer whitelist can execute `CREATE` or `CREATE2` opcodes on the ONE Network. Unauthorized attempts return `ErrUnauthorizedDeployment`.

The whitelist is managed in `params/one_config.go` and will be governed through on-chain governance in future releases.

### Gas-Free Model

The genesis block sets `baseFeePerGas` to `0`. Transactions cost zero gas fees. Spam prevention is handled through per-account rate limiting rather than economic gas costs. Node operators are compensated through the EXPL NET distribution mechanism, not transaction fees.

## Upstream

ONE Chain is forked from [go-ethereum v1.14.12](https://github.com/ethereum/go-ethereum/releases/tag/v1.14.12). The original Geth codebase is licensed under [LGPL-3.0](COPYING.LESSER).

Custom modifications are limited to:
- `params/config.go` — ONE Chain configuration and network registration
- `params/one_config.go` — permissioned deployment, rate limits
- `core/vm/evm.go` — deployer whitelist enforcement
- `core/vm/errors.go` — `ErrUnauthorizedDeployment` error type
- `version/version.go` — ONE Chain versioning

All other Geth packages remain unmodified and can be synced with upstream releases.

## Roadmap

- [x] Genesis configuration and chain identity
- [x] PoA consensus with configurable block time
- [x] Gas-free transaction model
- [x] Permissioned contract deployment (EVM-level enforcement)
- [ ] Multi-validator testnet
- [ ] Block explorer integration
- [ ] On-chain deployer governance
- [ ] EXPL NET node incentive distribution
- [ ] ERC-721 / ERC-1155 ecosystem token contracts
- [ ] Decentralized storage layer (node-hosted frontends)
- [ ] Decentralized compute layer (node-hosted backends)

## Contributing

ONE Chain is developed by the [EXPL.ONE](https://expl.one) foundation team. This is an ecosystem-specific chain — external contributions should align with the project roadmap. Open an issue before submitting a pull request.

## License

ONE Chain is based on go-ethereum, licensed under the [GNU Lesser General Public License v3.0](COPYING.LESSER). Custom ONE Network modifications follow the same license.
