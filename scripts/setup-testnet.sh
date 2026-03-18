#!/bin/bash
# ONE Chain — Local Testnet Setup
# This script creates a validator account, generates genesis, and starts a single-node testnet.

set -e

DATADIR="$HOME/.one-chain"
CHAIN_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "================================================"
echo "  ONE Network — Local Testnet Setup"
echo "  Chain ID: 311801"
echo "  Consensus: Proof of Authority (Clique)"
echo "  Gas: Free (zero base fee)"
echo "  Block Time: 3 seconds"
echo "================================================"
echo ""

# Step 1: Build the node binary
echo "[1/4] Building one-chain node..."
cd "$CHAIN_DIR"
go build -o "$CHAIN_DIR/build/bin/one-node" ./cmd/geth
echo "  -> Built: $CHAIN_DIR/build/bin/one-node"
echo ""

ONE_NODE="$CHAIN_DIR/build/bin/one-node"

# Step 2: Create validator account if needed
if [ ! -d "$DATADIR/keystore" ] || [ -z "$(ls -A "$DATADIR/keystore" 2>/dev/null)" ]; then
    echo "[2/4] Creating validator account..."
    echo "  -> You will be asked to set a password for the validator account."
    $ONE_NODE account new --datadir "$DATADIR"
    echo ""
else
    echo "[2/4] Validator account already exists, skipping..."
    echo ""
fi

# Get the validator address
VALIDATOR=$(ls "$DATADIR/keystore/" | head -1 | grep -oP '[0-9a-f]{40}')
if [ -z "$VALIDATOR" ]; then
    echo "ERROR: Could not find validator address in keystore."
    exit 1
fi
echo "  Validator address: 0x$VALIDATOR"
echo ""

# Step 3: Generate genesis with the validator address
echo "[3/4] Generating genesis block..."

# Clique extradata: 32 bytes vanity + 20 bytes signer address + 65 bytes seal
EXTRA_VANITY="0000000000000000000000000000000000000000000000000000000000000000"
EXTRA_SEAL="0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
EXTRA_DATA="0x${EXTRA_VANITY}${VALIDATOR}${EXTRA_SEAL}"

cat > "$CHAIN_DIR/genesis-local.json" << EOF
{
  "config": {
    "chainId": 311801,
    "homesteadBlock": 0,
    "eip150Block": 0,
    "eip155Block": 0,
    "eip158Block": 0,
    "byzantiumBlock": 0,
    "constantinopleBlock": 0,
    "petersburgBlock": 0,
    "istanbulBlock": 0,
    "berlinBlock": 0,
    "londonBlock": 0,
    "shanghaiTime": 0,
    "cancunTime": 0,
    "terminalTotalDifficulty": 0,
    "clique": {
      "period": 3,
      "epoch": 30000
    }
  },
  "difficulty": "1",
  "gasLimit": "30000000",
  "baseFeePerGas": "0",
  "extraData": "$EXTRA_DATA",
  "alloc": {
    "0x$VALIDATOR": {
      "balance": "1000000000000000000000000000"
    }
  },
  "coinbase": "0x0000000000000000000000000000000000000000",
  "timestamp": "0x0",
  "parentHash": "0x0000000000000000000000000000000000000000000000000000000000000000",
  "nonce": "0x0000000000000000",
  "mixhash": "0x0000000000000000000000000000000000000000000000000000000000000000"
}
EOF

echo "  -> Genesis written to: $CHAIN_DIR/genesis-local.json"
echo ""

# Step 4: Initialize the chain
echo "[4/4] Initializing chain database..."
$ONE_NODE init --datadir "$DATADIR" "$CHAIN_DIR/genesis-local.json"
echo ""

echo "================================================"
echo "  Setup complete!"
echo ""
echo "  To start the node:"
echo "    $ONE_NODE \\"
echo "      --datadir $DATADIR \\"
echo "      --networkid 311801 \\"
echo "      --mine \\"
echo "      --miner.etherbase 0x$VALIDATOR \\"
echo "      --unlock 0x$VALIDATOR \\"
echo "      --allow-insecure-unlock \\"
echo "      --http \\"
echo "      --http.addr 0.0.0.0 \\"
echo "      --http.port 8545 \\"
echo "      --http.api eth,net,web3,txpool,clique \\"
echo "      --http.corsdomain '*' \\"
echo "      --nodiscover"
echo ""
echo "  The RPC will be available at http://localhost:8545"
echo "  MetaMask: Add network with Chain ID 311801, RPC http://localhost:8545"
echo "================================================"
