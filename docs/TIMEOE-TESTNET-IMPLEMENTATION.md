# TIMEŒ testnet Jetton workspace

This branch prepares the TIMEŒ Jetton testnet workstream. It does not deploy a contract or authorize any token mint, transfer, claim, liquidity operation, sale, or mainnet transaction.

## Confirmed configuration

- Name: TIMEŒ
- Symbol: TIMEOE
- Network for development: TON testnet only (network id `-3`)
- Standard: TON Jetton / TEP-74
- Metadata: TEP-64
- Decimals: **9** (confirmed)
- Maximum planned supply: 1,000,000,000 TIMEOE
- Smallest unit: 0.000000001 TIMEOE
- Whole-token conversion: 1 TIMEOE = 1,000,000,000 base units

## Toolchain and reference implementation

Use the current official TON Acton Jetton template and the TON Core Jetton v2.1 Tolk reference implementation. TON's current documentation recommends Jetton 2.0 for new projects.

Official references:
- Create a Jetton with Acton: https://docs.ton.org/contracts/standard/tokens/jettons/create
- TON Core Acton contracts: https://github.com/ton-blockchain/acton-contracts/tree/master/jetton-v2.1
- Jetton comparison: https://docs.ton.org/contracts/standard/tokens/jettons/comparison
- TEP-74: https://github.com/ton-blockchain/TEPs/blob/master/text/0074-jettons-standard.md
- TEP-64: https://github.com/ton-blockchain/TEPs/blob/master/text/0064-token-data-standard.md

Create the current official template in a clean development environment:

```bash
acton --version
acton new timeoe-jetton --template jetton --agents
cd timeoe-jetton
```

Use Acton 1.2.0 or later as specified by the current TON guide. Keep the template's upstream tests and scripts; do not replace them with a hand-written minimal Jetton implementation.

## TIMEOE metadata environment

Create a local `.env` from the upstream `.env.example` and set:

```dotenv
JETTON_NAME="TIMEŒ"
JETTON_SYMBOL="TIMEOE"
JETTON_DESCRIPTION="TIMEŒ ecosystem utility token on TON"
JETTON_DECIMALS="9"
```

Do not commit a real wallet seed, private key, TON Center API key, or populated `.env` file. Use a dedicated testnet wallet, not the project's treasury or personal mainnet wallet.

## Required contract changes before deployment

The upstream reference implementation is a standard Jetton foundation, not the final TIMEOE fixed-cap implementation. Before any testnet deployment:

1. Add a hard maximum-supply guard to the mint path: `totalSupply + requestedMint <= 1_000_000_000_000_000_000` base units (1 billion tokens at 9 decimals).
2. Ensure no code-upgrade or alternate admin path can bypass the supply guard.
3. Define an explicit, auditable mint-close procedure and test it. A zero/renounced admin alone is not a substitute for a tested cap.
4. Decide whether the testnet exercise uses a small clearly-labelled test supply or the full planned cap. Do not mint the full supply merely to test deployment.
5. Preserve standard TEP-74 transfer/burn behavior and TEP-89 wallet discovery.
6. Add regression tests for cap boundary, over-cap rejection, unauthorized mint, mint-close behavior, wallet address derivation, transfers, burns, bounce handling and metadata.

The v2.1 reference contains administrative and upgrade capabilities. Those paths must be reviewed and constrained for TIMEOE's fixed-cap policy; do not deploy the upstream contract unchanged as if it already enforces the TIMEOE cap.

## Build and local verification

After creating the Acton workspace and applying the TIMEOE-specific changes:

```bash
acton build
acton test
```

Do not proceed to testnet deployment unless all upstream and TIMEOE-specific tests pass. Record the Acton/compiler version, source commit, build artifacts, test output, and code hashes.

## Testnet deployment gate

Testnet deployment requires a dedicated testnet wallet and testnet TON for fees. The deployer must review the wallet address, network id `-3`, contract code hash, metadata, and deployment transaction before signing.

No testnet wallet credentials are stored in this repository. No deployer wallet is selected or funded here. No deployment or mint transaction has been sent.

## Mainnet restriction

Mainnet remains explicitly out of scope. It requires a separate approval after testnet verification, independent smart-contract review, legal review, and confirmation of final allocation wallets and vesting arrangements.

## License and provenance

The Jetton v2.1 reference is maintained by TON Core under the MIT License. Preserve its license and attribution notices in any copied or modified upstream source files.
