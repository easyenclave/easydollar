# EasyDollar: The Economic Layer for Confidential Computing

**Version 0.1 — February 2026**

---

## 1. Introduction

Confidential computing — running code inside hardware-attested trusted execution environments — solves the trust problem. Intel TDX, AMD SEV, and ARM CCA let you prove *what code is running* to anyone, without trusting the operator.

But trust is only half the equation. The other half is economics.

Who pays for the hardware? Why would anyone provide TDX machines to a network? How do application deployers pay for compute? And how do you enforce payment terms when the execution environment is designed to be tamper-proof?

EasyDollar is the answer: a USD-denominated economic layer that connects hardware providers, application deployers, and smart contracts in a single system anchored by TDX attestation.

## 2. The Problem

EasyEnclave makes it easy to deploy applications to TDX enclaves. But the current model assumes a single operator runs all the hardware. This doesn't scale.

**For hardware providers (agents):**
- Running TDX machines costs real money — electricity, hardware, bandwidth
- There is no mechanism to compensate providers for their compute
- Without economic incentive, the network depends on altruism or a single operator

**For application deployers:**
- Deployers get free compute with no usage limits
- There is no way to reserve capacity or guarantee availability
- Free resources lead to abuse and waste

**For the network:**
- No price signal means no way to allocate scarce hardware efficiently
- No settlement layer means no programmable payment logic
- No cross-chain connectivity means the network exists in isolation

EasyDollar solves all three problems with a single design: USD credits on the control plane, metered billing, and an optional EVM for programmable settlement.

## 3. EasyDollar Overview

EasyDollar adds three capabilities to EasyEnclave:

1. **Earn** — Agent operators register TDX hardware, pass attestation, receive workloads, and earn USD per compute-hour.
2. **Pay** — Deployers fund their account with USD credits, deploy applications, and get metered billing based on resource usage.
3. **Program** — An optional USD-native EVM chain runs inside a TDX enclave, enabling smart contracts where `msg.value` is denominated in dollars.

The system is designed so you don't need the EVM to use EasyDollar. The control plane credit ledger handles simple billing. The EVM is there for deployers and agents who want programmable payments, escrow, SLAs, or cross-chain interop.

### Design Principles

- **USD-native.** No token. No speculation. Credits are denominated in US dollars.
- **Attestation-first.** Every economic action is backed by TDX attestation. Agents prove their hardware is genuine. The EVM proves its execution is correct.
- **Opt-in complexity.** Simple billing works out of the box. The EVM and cross-chain features are available but never required.

## 4. How Agents Earn

An agent is a machine running the EasyEnclave agent software inside a TDX trust domain. Today, agents register, pass attestation, and receive deployment instructions. EasyDollar adds an economic reward.

### The earning flow

```
Register TDX hardware
        |
        v
Pass attestation (MRTD verification)
        |
        v
Receive workloads from control plane
        |
        v
Report resource usage (CPU-hours, memory-hours, GPU-hours)
        |
        v
Earn USD credits per compute-hour
```

### Pricing

The control plane publishes a rate card:

| Resource       | Unit          | Rate        |
|---------------|---------------|-------------|
| CPU            | vCPU-hour     | $0.04       |
| Memory         | GB-hour       | $0.005      |
| GPU (passthrough) | GPU-hour  | $0.50       |
| Storage        | GB-month      | $0.10       |

Rates are set by the control plane operator and can be updated. In the future, a market mechanism could let agents and deployers negotiate rates.

### Usage reporting

Agents report resource usage to the control plane at regular intervals (default: every 5 minutes). The control plane verifies that:

1. The agent is still attested (TDX quote is fresh)
2. The reported usage is consistent with the deployments assigned to that agent
3. The deployer has sufficient credits to cover the usage

If all checks pass, the agent's balance is credited and the deployer's balance is debited.

### Payouts

Agent operators can withdraw their USD balance through the configured payment method (bank transfer, stablecoin, etc.). The specific payout mechanism is outside the scope of this document and will depend on the control plane operator's payment infrastructure.

## 5. How Deployers Pay

Deployers are users who publish and deploy applications through EasyEnclave. EasyDollar adds a credit system so deployers pay for the resources their applications consume.

### The payment flow

```
Fund account with USD credits
        |
        v
Deploy application (specify resource requirements)
        |
        v
Control plane assigns deployment to agent
        |
        v
Metered billing: CPU, memory, GPU, storage
        |
        v
Credits debited per billing interval
```

### Account funding

Deployers add credits to their account through the control plane API or UI. The funding mechanism is pluggable — credit card, wire transfer, stablecoin deposit, or manual top-up by an administrator.

### Resource metering

Each deployment specifies resource requests (CPU, memory, optional GPU). The control plane meters actual usage:

```json
{
  "deployment_id": "my-app-v3",
  "agent_id": "agent-42",
  "interval": "2026-02-06T12:00:00Z/PT5M",
  "usage": {
    "cpu_vcpu_hours": 0.167,
    "memory_gb_hours": 0.833,
    "gpu_hours": 0.0
  },
  "cost_usd": 0.011
}
```

### Spending controls

Deployers can set:
- **Budget cap** — Maximum USD spend per month. Deployments are paused when the cap is reached.
- **Rate alert** — Notification when spend rate exceeds a threshold.
- **Auto-fund** — Automatically add credits when balance drops below a threshold.

### Insufficient funds

When a deployer's balance reaches zero:
1. Active deployments receive a 1-hour grace period
2. The deployer is notified
3. After the grace period, deployments are suspended (not deleted)
4. Deployments resume automatically when the account is funded

## 6. The EVM

EasyDollar includes an optional EVM (Ethereum Virtual Machine) that runs as an EasyEnclave application inside a TDX enclave. This is not a blockchain — it's a single-node EVM where the trust comes from hardware attestation, not consensus.

### Why an EVM?

- **Standard tooling.** Solidity, Hardhat, ethers.js, MetaMask — the entire Ethereum ecosystem works out of the box.
- **Programmable payments.** Escrow, milestone-based payment, SLA enforcement, revenue sharing — all expressible as smart contracts.
- **USD-native.** The native unit is USD, not ETH. `msg.value` is in dollars. No gas token speculation.
- **Attested execution.** The EVM runs in a TDX enclave. Anyone can verify the code by checking the attestation chain.

### Architecture

```
┌─────────────────────────────────────────────┐
│  TDX Enclave                                │
│  ┌───────────────────────────────────────┐  │
│  │  EasyDollar EVM                       │  │
│  │  - USD-native (no gas token)          │  │
│  │  - Standard JSON-RPC interface        │  │
│  │  - Cross-chain precompiles            │  │
│  │  - State backed by control plane      │  │
│  └───────────────────────────────────────┘  │
│  Attestation: TDX quote → ITA → CP verify   │
└─────────────────────────────────────────────┘
         │
         │ JSON-RPC (eth_call, eth_sendTransaction, ...)
         │
    ┌────┴────┐
    │ Clients │  MetaMask, ethers.js, Hardhat, etc.
    └─────────┘
```

### Gas model

Gas exists for computation metering, but gas is priced in USD and paid from the sender's EasyDollar balance. There is no separate gas token. The gas price is fixed by the control plane (e.g., 1 gas = $0.000000001) and adjusted based on network load.

### State and persistence

The EVM state (accounts, contract storage) is persisted by the control plane. The enclave holds the execution engine; the control plane holds the canonical state. This means:

- EVM state survives enclave restarts
- Multiple EVM instances can run for redundancy (same state, different enclaves)
- State can be checkpointed and audited

### Deploying contracts

Standard Solidity workflow:

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Escrow {
    address public deployer;
    address public agent;
    uint256 public amount; // in USD (wei = microdollars)

    constructor(address _agent) payable {
        deployer = msg.sender;
        agent = _agent;
        amount = msg.value; // USD amount
    }

    function release() external {
        require(msg.sender == deployer);
        payable(agent).transfer(amount);
    }
}
```

## 7. Cross-Chain Vision

The most powerful feature of an attested EVM is cross-chain interop. Because the EVM runs inside a TDX enclave, it can hold private keys and sign transactions on external chains — and anyone can verify that the signing code is correct by checking the attestation.

### The cross-chain precompile

EasyDollar exposes a native precompile at a fixed address that allows Solidity contracts to read from and write to external EVM chains:

```solidity
interface ICrossChain {
    /// Read state from an external chain
    function readState(
        uint256 chainId,
        address target,
        bytes calldata data
    ) external view returns (bytes memory result);

    /// Send a transaction to an external chain
    function sendTransaction(
        uint256 chainId,
        address target,
        uint256 value,
        bytes calldata data
    ) external returns (bytes32 txHash);

    /// Check the status of a cross-chain transaction
    function transactionStatus(
        bytes32 txHash
    ) external view returns (uint8 status);

    /// Get the attested RPC endpoint for a chain
    function getEndpoint(
        uint256 chainId
    ) external view returns (string memory rpcUrl);
}
```

### How it works

1. **RPC discovery.** The control plane maintains a registry of RPC endpoints for external chains. Each endpoint is discovered and verified through EasyEnclave's attestation system — if the RPC node runs in a TDX enclave, its responses are attested.

2. **Read path.** `readState()` calls the external chain's RPC endpoint, executes an `eth_call`, and returns the result. The enclave verifies the response against the chain's state proof (where available).

3. **Write path.** `sendTransaction()` constructs and signs a transaction using a private key held inside the enclave. The signed transaction is broadcast to the external chain. The enclave tracks the transaction until confirmation.

4. **Trust model.** The external chain trusts the enclave because the enclave's code is attested. The enclave trusts the external chain because it verifies state proofs or uses attested RPC endpoints. Neither side needs to trust an intermediary.

### Supported chains (future)

Any EVM-compatible chain can be supported by adding its RPC endpoint to the control plane registry:

- Ethereum mainnet and L2s (Arbitrum, Optimism, Base)
- Polygon
- BNB Chain
- Avalanche C-Chain
- Any chain with a JSON-RPC interface

## 8. Architecture

The full EasyDollar architecture has three layers:

```
┌──────────────────────────────────────────────────────────┐
│                    Control Plane                          │
│                                                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────┐ │
│  │  Credit   │  │  Billing │  │  Agent   │  │  App    │ │
│  │  Ledger   │  │  Engine  │  │  Mgmt    │  │  Store  │ │
│  └──────────┘  └──────────┘  └──────────┘  └─────────┘ │
│                                                          │
│  USD balances, metering, payouts, rate cards             │
└──────────────────────────┬───────────────────────────────┘
                           │
                           │ Settlement (optional)
                           │
┌──────────────────────────┴───────────────────────────────┐
│                EasyDollar EVM (TDX Enclave)               │
│                                                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────────┐   │
│  │  USD-    │  │  Smart   │  │  Cross-Chain         │   │
│  │  Native  │  │  Contracts│  │  Precompiles         │   │
│  │  Accounts│  │  (Escrow, │  │  (Read/Write to      │   │
│  │          │  │  SLAs...) │  │  external chains)    │   │
│  └──────────┘  └──────────┘  └──────────────────────┘   │
│                                                          │
│  Attested execution, JSON-RPC, standard Solidity tooling │
└──────────────────────────┬───────────────────────────────┘
                           │
                           │ Cross-chain calls
                           │
┌──────────────────────────┴───────────────────────────────┐
│                    External Chains                        │
│                                                          │
│  Ethereum  ·  Arbitrum  ·  Base  ·  Polygon  ·  ...     │
│                                                          │
│  Attested RPC discovery via EasyEnclave                  │
└──────────────────────────────────────────────────────────┘
```

### Layer 1: Control Plane Credit Ledger

The control plane already manages agents, apps, and deployments. EasyDollar adds:

- **Credit ledger** — Double-entry bookkeeping for USD balances. Every credit has a corresponding debit.
- **Billing engine** — Processes usage reports from agents, calculates costs, and updates balances.
- **Rate card** — Published pricing for compute resources.
- **Payout system** — Transfers earned USD to agent operators.

This layer works without the EVM. Deployers fund their account, deploy apps, and get billed. Agents run workloads and get paid. Simple.

### Layer 2: EasyDollar EVM

For users who want programmable money, the EVM adds:

- **USD-native accounts** — Balances are in USD. Transfers move dollars.
- **Smart contracts** — Standard Solidity. Escrow, SLAs, revenue sharing, auctions.
- **Control plane sync** — EVM balances are backed by the control plane ledger. Depositing to the EVM debits your CP balance; withdrawing credits it back.

### Layer 3: Cross-Chain Precompiles

The EVM's killer feature. Because it runs in an attested enclave:

- It can hold private keys securely
- It can sign transactions on any external chain
- Anyone can verify the signing logic by checking attestation
- No bridge tokens, no validators, no multisigs — just hardware attestation

## 9. Trust Model

EasyDollar's security rests on TDX attestation at every layer.

### What TDX proves

- **Code integrity.** The MRTD (measurement of the trust domain) proves exactly what code is running inside the enclave.
- **Isolation.** The TDX hardware prevents the host operator from reading or modifying enclave memory.
- **Freshness.** Attestation quotes include a timestamp and nonce, proving the measurement is current.

### Trust chain

```
Intel TDX Hardware
    │
    │ generates quote
    │
TDX Quote (signed by CPU)
    │
    │ verified by
    │
Intel Trust Authority (ITA)
    │
    │ token issued to
    │
EasyEnclave Control Plane
    │
    │ verifies agent/EVM
    │
Economic Actions (billing, settlement, cross-chain)
```

### What this means for EasyDollar

1. **Agent earnings are legitimate.** An agent can only earn credits if its TDX attestation is valid. A compromised machine cannot fake attestation and collect payments.

2. **EVM execution is correct.** The EVM runs in an attested enclave. Anyone can verify that the EVM code matches the expected measurement. A malicious operator cannot modify the EVM to steal funds.

3. **Cross-chain signatures are trustworthy.** The enclave holds signing keys in attested memory. The signing logic is measured and verified. External chains can trust that transactions signed by the enclave were produced by the correct code.

4. **The control plane is auditable.** While the control plane itself may not run in an enclave (it manages the network), all economic actions are backed by attestation evidence that can be independently verified.

### Limitations

- **TDX is not perfect.** Side-channel attacks and hardware vulnerabilities exist. EasyDollar's security is bounded by TDX's security.
- **The control plane is trusted.** The current design trusts the control plane operator for billing and balance management. Future work may move the ledger into an attested enclave.
- **Cross-chain finality.** Cross-chain transactions depend on the target chain's finality. EasyDollar cannot guarantee that a transaction on an external chain won't be reverted.

---

## Summary

EasyDollar turns EasyEnclave from a deployment platform into an economic network:

| Component | What it does | Required? |
|-----------|-------------|-----------|
| Credit Ledger | USD balances, billing, payouts | Yes |
| Billing Engine | Metered compute billing | Yes |
| EVM | Programmable payments, smart contracts | No |
| Cross-Chain | Read/write to external EVM chains | No |

The design is deliberately incremental. You can use EasyDollar today for simple billing (credit ledger + billing engine). The EVM adds programmable money. Cross-chain adds connectivity to the broader crypto ecosystem. Each layer is optional and builds on the one below it.

**EasyDollar: earn by providing hardware, pay for what you use, program the rest.**
