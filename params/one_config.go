// Copyright 2024 The ONE Network Authors
// ONE Chain — permissioned deployment and gas-free configuration.

package params

import (
	"sync"

	"github.com/ethereum/go-ethereum/common"
)

// ONE Network configuration constants
const (
	// ONENetworkName is the human-readable name of the network.
	ONENetworkName = "ONE Network"

	// ONEChainIDValue is the numeric chain ID (311801).
	ONEChainIDValue = 311_801

	// ONEBlockTime is the target block time in seconds.
	ONEBlockTime = 3

	// ONEMaxTxPerAccountPerBlock is the rate limit for gas-free transactions.
	// Prevents spam without requiring gas fees.
	ONEMaxTxPerAccountPerBlock = 20
)

// Permissioned deployment — only whitelisted addresses can deploy contracts.
// This is enforced at the EVM level in core/vm/evm.go.
var (
	oneDeployersMu sync.RWMutex

	// oneAuthorizedDeployers is the set of addresses allowed to deploy contracts.
	// Initially only the foundation address. More can be added via governance
	// or the ONE Ventures approval flow.
	oneAuthorizedDeployers = map[common.Address]bool{
		// ONE Foundation deployer — replace with your actual foundation address
		common.HexToAddress("0x0000000000000000000000000000000000000001"): true,
	}
)

// IsONEChain returns true if the given chain ID matches the ONE Network.
func IsONEChain(chainID uint64) bool {
	return chainID == ONEChainIDValue
}

// IsAuthorizedDeployer checks if an address is permitted to deploy contracts
// on the ONE Network.
func IsAuthorizedDeployer(addr common.Address) bool {
	oneDeployersMu.RLock()
	defer oneDeployersMu.RUnlock()
	return oneAuthorizedDeployers[addr]
}

// AddAuthorizedDeployer adds an address to the deployer whitelist.
// In production this should be gated behind governance or multisig.
func AddAuthorizedDeployer(addr common.Address) {
	oneDeployersMu.Lock()
	defer oneDeployersMu.Unlock()
	oneAuthorizedDeployers[addr] = true
}

// RemoveAuthorizedDeployer removes an address from the deployer whitelist.
func RemoveAuthorizedDeployer(addr common.Address) {
	oneDeployersMu.Lock()
	defer oneDeployersMu.Unlock()
	delete(oneAuthorizedDeployers, addr)
}
