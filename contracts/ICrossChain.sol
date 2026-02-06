// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ICrossChain — EasyDollar cross-chain precompile interface
/// @notice Native precompile deployed at a fixed address in the EasyDollar EVM.
///         Allows Solidity contracts to read state from and send transactions to
///         external EVM chains. Trust is anchored by TDX attestation of the
///         enclave running the EVM.
/// @dev Precompile address: 0x000000000000000000000000000000000000CC01
interface ICrossChain {

    /// @notice Status of a cross-chain transaction
    enum TxStatus {
        Unknown,    // Transaction not found
        Pending,    // Broadcast but not confirmed
        Confirmed,  // Included in a block and finalized
        Failed      // Reverted or dropped
    }

    /// @notice Emitted when a cross-chain transaction is submitted
    /// @param txHash Hash used to track the transaction
    /// @param chainId Target chain ID
    /// @param target Target contract address
    /// @param value USD value sent (in wei = microdollars)
    event CrossChainSent(
        bytes32 indexed txHash,
        uint256 indexed chainId,
        address target,
        uint256 value
    );

    /// @notice Emitted when a cross-chain transaction reaches a final state
    /// @param txHash Hash of the tracked transaction
    /// @param status Final status (Confirmed or Failed)
    event CrossChainFinalized(
        bytes32 indexed txHash,
        TxStatus status
    );

    /// @notice Read state from an external chain via eth_call
    /// @param chainId EIP-155 chain ID of the target chain
    /// @param target Contract address to call on the target chain
    /// @param data ABI-encoded calldata for the call
    /// @return result ABI-encoded return data from the external call
    function readState(
        uint256 chainId,
        address target,
        bytes calldata data
    ) external view returns (bytes memory result);

    /// @notice Send a transaction to an external chain
    /// @dev The enclave signs the transaction with a key held in attested memory.
    ///      The caller's EasyDollar balance is debited for the value + estimated
    ///      gas cost on the target chain.
    /// @param chainId EIP-155 chain ID of the target chain
    /// @param target Contract address (or EOA) on the target chain
    /// @param value Native currency value to send (in target chain units)
    /// @param data ABI-encoded calldata for the transaction
    /// @return txHash Tracking hash for the cross-chain transaction
    function sendTransaction(
        uint256 chainId,
        address target,
        uint256 value,
        bytes calldata data
    ) external returns (bytes32 txHash);

    /// @notice Check the status of a previously submitted cross-chain transaction
    /// @param txHash Tracking hash returned by sendTransaction
    /// @return status Current status of the transaction
    function transactionStatus(
        bytes32 txHash
    ) external view returns (TxStatus status);

    /// @notice Get the attested RPC endpoint URL for a registered chain
    /// @dev Returns an empty string if the chain is not registered.
    ///      Endpoints are discovered and verified through EasyEnclave attestation.
    /// @param chainId EIP-155 chain ID
    /// @return rpcUrl The RPC endpoint URL
    function getEndpoint(
        uint256 chainId
    ) external view returns (string memory rpcUrl);
}
