# EasyDollar

**The economic layer for confidential computing.**

EasyDollar adds USD-denominated economics to [EasyEnclave](https://github.com/easyenclave/easyenclave) — so hardware providers get paid, deployers pay for what they use, and smart contracts settle in dollars.

- **Earn** — Provide TDX hardware to the network and earn USD per compute-hour
- **Pay** — Fund your account, deploy apps, get metered billing
- **Program** — Optional USD-native EVM for escrow, SLAs, and programmable payments

## How It Works

```
┌─────────────────────────────────────────────────────┐
│              Control Plane Credit Ledger             │
│         USD balances · metering · payouts            │
└────────────────────────┬────────────────────────────┘
                         │ settlement (optional)
┌────────────────────────┴────────────────────────────┐
│           EasyDollar EVM (TDX Enclave)              │
│    USD-native · smart contracts · cross-chain       │
└────────────────────────┬────────────────────────────┘
                         │ cross-chain calls
┌────────────────────────┴────────────────────────────┐
│              External EVM Chains                    │
│     Ethereum · Arbitrum · Base · Polygon · ...      │
└─────────────────────────────────────────────────────┘
```

1. **Agents** register TDX hardware, pass attestation, run workloads, earn USD
2. **Deployers** fund accounts, deploy apps, pay metered rates for CPU/memory/GPU
3. **EVM contracts** handle programmable payments — escrow, milestone releases, SLA enforcement
4. **Cross-chain precompiles** let Solidity contracts read/write to any EVM chain, with the enclave as trust anchor

## Whitepaper

Read the full design: **[WHITEPAPER.md](WHITEPAPER.md)**

## Quick Start

*Coming soon.* EasyDollar is under active development.

```bash
# Fund your account
curl -X POST https://app.easyenclave.com/api/v1/credits/deposit \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"amount_usd": 100.00}'

# Deploy an app (billing starts automatically)
curl -X POST https://app.easyenclave.com/api/v1/apps/my-app/deploy \
  -H "Authorization: Bearer $TOKEN"

# Check your balance
curl https://app.easyenclave.com/api/v1/credits/balance \
  -H "Authorization: Bearer $TOKEN"
```

## Repository Structure

```
contracts/          Solidity interfaces (cross-chain precompile spec)
www/                Landing page (easydollar.com)
WHITEPAPER.md       Economic model and architecture
```

## Links

- [EasyEnclave](https://github.com/easyenclave/easyenclave) — The app store for confidential computing
- [Whitepaper](WHITEPAPER.md) — Full design document
- [API Docs](https://app.easyenclave.com/docs) — EasyEnclave API reference
- [Landing Page](https://easydollar.com) — EasyDollar public site

## License

MIT
