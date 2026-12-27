# TIMEŒ Jetton — Fixed-Supply Security Design

Status: pre-implementation security requirements
Network scope: TON testnet during development
Token: TIMEŒ (TIMEOE)
Decimals: 9
Maximum supply: 1,000,000,000 TIMEOE = 1,000,000,000,000,000,000 base units (10^18)

This document is a design gate. It is not deployed contract code, an audit, or authorization to deploy or mint.

## 1. Required supply invariant

At every reachable contract state:

`0 <= total_supply <= MAX_SUPPLY_BASE_UNITS`

where `MAX_SUPPLY_BASE_UNITS = 1_000_000_000_000_000_000`.

Every mint path must:
1. Authenticate the permitted minter authority.
2. Reject if minting is closed.
3. Reject zero or otherwise invalid mint amounts according to the implementation's explicit policy.
4. Check using integer arithmetic without overflow: `amount <= MAX_SUPPLY_BASE_UNITS - total_supply`.
5. Update total supply and dispatch the recipient wallet message atomically according to TON message semantics; bounce handling must not create a supply/balance mismatch.

Do not use floating-point arithmetic for token quantities.

## 2. Authority and upgrade threat model

The official Acton Jetton template is a starting point, not proof that TIMEŒ is capped. The upstream template exposes administrative operations, and the upstream minter implementation must be inspected at the exact pinned commit used by the project.

For the TIMEŒ fixed-supply design:
- Remove or permanently disable any minter code-upgrade path unless an independently reviewed mechanism proves it cannot alter the cap or mint policy.
- No metadata update, admin transfer, wallet-code update, or governance route may bypass the supply invariant.
- Prefer immutable metadata embedded or referenced by a content-addressed, pinned resource before deployment.
- Use a multisig-controlled admin during testnet development; never put a mnemonic or private key in GitHub, CI logs, or repository secrets unless the workflow truly requires it.
- If mint closure is provided, it must be one-way and tested against every mint entry point.
- Reaching the cap must independently make further minting impossible, even if a closure message is never sent.

A zero-address admin transfer is not a substitute for a hard cap. It may also disable other admin functions and must not be used as a shortcut without reviewing the exact template semantics.

## 3. Jetton standard and message safety

Preserve the official Jetton master/wallet architecture and required TEP-74 behaviour, including wallet derivation, transfers, burns, notifications/forwarding behaviour, and bounce handling. Preserve TEP-64 metadata compatibility and TEP-89 discovery support if present in the selected upstream template.

The master supply accounting and wallet balances must remain consistent under failed or bounced internal messages. Test both successful and failed message paths in the emulator.

## 4. Required tests before testnet deployment

### Supply boundaries
- Mint one base unit when supply is one base unit below cap: succeeds and total supply equals cap.
- Mint exactly the remaining supply: succeeds.
- Mint one base unit above remaining supply: rejected and state unchanged.
- Any mint when total supply is already cap: rejected.
- Integer overflow and malformed/negative amount attempts: rejected safely.

### Authority and closure
- Unauthorized mint is rejected.
- Authorized mint before closure is accepted only within cap.
- Mint after closure is rejected.
- Repeated closure is safe and cannot reopen minting.
- Admin transfer cannot grant a path that bypasses the cap.
- No code-upgrade or alternate opcode can restore minting or raise the cap.

### Jetton correctness
- Deterministic wallet address derivation.
- Transfer success and insufficient-balance rejection.
- Burn reduces wallet balance and master total supply correctly.
- Bounce paths preserve accounting invariants.
- Metadata name, symbol, decimals and URI are correct.

### Invariant/property tests
For generated sequences of valid and invalid mint, transfer, burn, closure and bounced-message operations, assert after every transaction:
`0 <= total_supply <= MAX_SUPPLY_BASE_UNITS`
and the sum of all wallet balances equals master total supply, subject to explicitly modelled in-flight messages.

## 5. Build and provenance gate

- Generate the project from the official Acton Jetton template using Acton >= 1.2.0.
- Pin the Acton version, upstream template commit, compiler version and dependencies.
- Retain upstream license and attribution.
- Run `acton build` and `acton test` in a clean reproducible environment.
- Record complete test logs, tool versions, source commit and compiled artifact hashes.
- Have an independent reviewer inspect all privileged message handlers and supply-changing code.
- Only after the above, prepare a separate TON testnet deployment review with the exact test wallet, network and transaction details.

## 6. Explicit non-authorization

This design note does not authorize mainnet deployment, token issuance, minting, transfers, public sale, claims, liquidity, exchange listing, or any real-money operation. Testnet deployment also requires a separate review and explicit owner approval of the exact transaction.
