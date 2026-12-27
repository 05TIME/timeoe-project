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

## 2A. Pinned upstream v2.1 review findings (2026-12-27)

Reviewed upstream repository: https://github.com/ton-blockchain/acton-contracts
Pinned upstream tree commit: `d721c3179696b453a9490fcfd2f30770f8c234b4`
Reviewed minter source: `jetton-v2.1/contracts/JettonMinter.tolk` (blob `6cc1ca9b9668526afc52a60666c2b86fe350fbc7`)
Reviewed governance tests: `jetton-v2.1/tests/admin-and-governance.test.tolk` (blob `4a2ceb2f6f7d898f0ddc7c60a58faa5eab0842e4`)

The upstream v2.1 implementation is a useful TEP-74/TEP-89 starting point, but it is **not suitable for TIMEŒ unchanged**:

1. **Uncapped mint path:** `MintNewJettons` authenticates the admin, then increments `storage.totalSupply` by the requested amount. There is no fixed maximum-supply check in this handler.
2. **Critical code/data upgrade path:** `UpgradeMinterCode` lets the admin call `contract.setCodePostponed(msg.newCode)` and `contract.setData(msg.newData)`. The upstream governance test explicitly demonstrates an admin upgrade changing total supply and metadata. A hard cap in only the current mint handler would therefore be bypassable by a privileged upgrade that replaces code and/or rewrites state.
3. **Admin drop is not a supply cap:** `DropMinterAdmin` sets the admin to null, but the separate upgrade route exists while admin authority remains. Renouncing admin after a verified initial mint can reduce control, but it does not replace a cap enforced on every state transition before renunciation.
4. **Mutable metadata:** `ChangeMinterMetadata` permits admin metadata changes. TIMEŒ must either deliberately retain this authority with transparent governance or remove/irreversibly disable it before deployment.

### Required TIMEŒ adaptation

- Remove the `UpgradeMinterCode` message variant and handler from the production TIMEŒ minter, not merely hide its script.
- Do not permit arbitrary replacement of contract data. Any migration path must preserve the supply invariant and be separately audited; safest initial release is no upgrade path.
- Add a hard cap check to every mint entry point using integer base units: `amount <= MAX_SUPPLY_BASE_UNITS - totalSupply`.
- Add a one-way mint-closed flag or equivalent irreversible state transition, while retaining the cap as an independent invariant.
- Decide metadata mutability before launch; preferred initial release is immutable metadata after deployment, or a narrowly constrained audited update policy.
- Add regression tests proving that no admin message, upgrade opcode, admin handover, closure path, or malformed message can increase supply above 10^18 or rewrite the cap.
- Re-run all upstream wallet, transfer, burn, bounce, discovery and protocol tests after adaptation.

**Review scope:** static source inspection of the pinned upstream files and their included tests. No compiler execution, dynamic analysis, formal verification or independent security audit has been performed. These findings are implementation blockers, not a certification of the upstream code.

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
