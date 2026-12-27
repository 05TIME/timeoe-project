# TIMEOE TON Jetton — implementation draft

This branch adapts the pinned TON Core Acton Jetton v2.1 reference implementation.

## Token parameters
- Name: TIMEŒ
- Symbol: TIMEOE
- Decimals: 9
- Maximum supply: 1,000,000,000 TIMEOE = 1,000,000,000,000,000,000 base units.
- Network target for this workstream: TON testnet only.

## Security changes in this draft
- Every admin mint is guarded before supply addition: stored supply must not already exceed the cap, and requested amount must be no greater than cap minus current supply.
- The privileged arbitrary code/data upgrade message is removed from the minter's accepted-message union and handler.
- Admin metadata mutation is removed; metadata is fixed at initialization.
- Existing irreversible admin-drop is the mint-closure mechanism. Once admin is dropped, no further mint can pass the admin check; there is no reactivation path in this source.

## Verification status
**UNVERIFIED DRAFT — NOT PRODUCTION READY.** The repository connection can write source files, but it does not provide an Acton compiler/runtime. `acton build` and `acton test` have not been executed here. No compiled BoC, passing test report, formal verification, independent audit, wallet, or deployment is claimed.

## Required local gate
Install Acton 1.2.0 or later, then run:

```sh
acton build
acton test
```

Resolve every compiler/test failure before opening a testnet deployment review. Do not deploy or mint from this draft.
