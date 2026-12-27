# TIMEŒ (TIMEOE) — TON Jetton Technical Specification
Status: Design baseline; testnet implementation not yet deployed.
Last updated: 2026-12-27

## 1. Purpose and scope

This document defines the approved tokenomics baseline and the implementation requirements for a future TON Jetton (TEP-74). It is a design and test specification, not authorization to deploy a mainnet contract, mint tokens, open claims, transfer tokens, create liquidity, or conduct a sale.

## 2. Token identity

- Name: TIMEŒ
- Symbol: TIMEOE
- Blockchain: TON
- Token interface: Jetton, TEP-74
- Metadata: TEP-64-compatible metadata
- Maximum supply: 1,000,000,000 TIMEOE
- Mint policy: no minting beyond the fixed maximum supply; mint authority must be irreversibly disabled after the approved initial issuance.
- Decimal precision: **9** (confirmed by project owner on 2026-12-27).
- Base-unit conversion: 1 TIMEOE = 1,000,000,000 base units.
- Maximum supply in base units: 1,000,000,000,000,000,000 (10^18).

The official Jetton master address, metadata URI/content, and verified source/build information must be published after deployment. Token identity must be established by the master contract address, not name or symbol alone.

## 3. Approved allocation baseline

| Allocation | Share | Maximum allocation |
|---|---:|---:|
| Community and focus rewards | 40% | 400,000,000 |
| Ecosystem growth and partnerships | 20% | 200,000,000 |
| Treasury and reserves | 15% | 150,000,000 |
| Team and contributors | 15% | 150,000,000 |
| Investors | 10% | 100,000,000 |
| Total | 100% | 1,000,000,000 |

These are allocation ceilings. They do not imply immediate circulation or a public sale.

## 4. Vesting and release policy

- Team and contributors: 12-month cliff followed by 36-month linear vesting.
- Investors: negotiated vesting and lockups, documented before any allocation.
- Community rewards: gradual release against published, verified participation rules.
- Ecosystem: milestone-based releases against approved partnership or ecosystem deliverables.
- Treasury: multisig custody, documented spending policy, and public reporting.

Exact dates, wallet addresses, vesting contract parameters, and beneficiary schedules remain to be specified before testnet deployment.

## 5. Focus Points separation

TIMEŒ Focus Points are an internal off-chain accounting unit in the TIMEBanjkee app. They are not TIMEOE tokens, are not transferable Jettons, and do not create an automatic right to claim TIMEOE. Any future conversion or distribution campaign requires a separately approved policy, eligibility rules, budget, anti-abuse controls, and legal review.

## 6. Contract architecture

Expected components:

1. Jetton master: token metadata, total supply, mint controls, and wallet discovery.
2. Jetton wallet: holder balances and TEP-74 transfer/notification behavior.
3. Vesting components: enforce team and any applicable investor lockups.
4. Treasury custody: multisig-controlled allocation wallet(s).
5. Distribution process: auditable, rate-limited campaign operations for community rewards.

Implementation must follow the current TON documentation and maintained reference implementations. Do not invent custom transfer semantics where standard Jetton behavior suffices.

## 7. Security requirements

- Use maintained TON tooling and audited/reference Jetton implementations.
- No hidden mint authority, unrestricted admin path, or undisclosed privileged transfer function.
- Verify master/wallet address derivation and metadata.
- Protect treasury and privileged operations with multisig.
- Separate treasury, vesting, operations, and distribution wallets.
- Validate integer amount handling and decimal conversion at all boundaries.
- Add replay protection and idempotency to off-chain distribution tooling.
- Publish contract source, compiler/tool versions, build reproducibility data, and audit findings.
- Obtain independent smart-contract security review before mainnet.
- Obtain jurisdiction-specific legal review before public distribution, fundraising, or sale.

## 8. Testnet test plan

### A. Deployment and metadata
- Deploy master and wallet implementation to TON testnet only.
- Confirm name, symbol, decimals, and metadata resolve consistently.
- Confirm the master address and wallet derivation match the published configuration.
- Confirm total supply equals the intended test issuance.

### B. Supply controls
- Verify initial issuance cannot exceed 1,000,000,000 TIMEOE.
- Test all mint authorization paths.
- Verify mint authority is irreversibly disabled after issuance.
- Verify no alternate administrative path can increase supply.

### C. Transfers
- Test standard transfer, notification, and excess handling.
- Test insufficient balance and malformed payload rejection.
- Test recipient wallet deployment/derivation behavior.
- Test bounce and failure handling.
- Verify balances and supply accounting after each transaction.

### D. Vesting
- Test cliff boundary conditions.
- Test linear release calculations and rounding.
- Test early withdrawal rejection.
- Test beneficiary and administrator authorization.
- Test schedule immutability or explicitly governed amendment rules.

### E. Distribution tooling
- Test duplicate request/idempotency behavior.
- Test allowlist and eligibility checks.
- Test rate limits and campaign budget ceilings.
- Ensure Focus Points cannot be converted or claimed by default.
- Verify complete audit logs for every distribution operation.

### F. Operational security
- Test multisig thresholds and signer rotation procedure.
- Test key-loss and signer-unavailability recovery procedures.
- Test emergency pause only where supported and clearly disclosed; document its scope and limits.
- Conduct independent review and resolve all critical/high findings before mainnet.

## 9. Launch gates

Mainnet deployment is blocked until all of the following are complete:

- Decimal precision confirmed at 9 decimals.
- Allocation wallet and vesting schedules documented.
- Contract and distribution code reviewed.
- Testnet test suite passes.
- Independent security review completed with critical/high findings resolved.
- Legal and compliance review completed for intended jurisdictions and distribution model.
- Final mainnet deployment and initial issuance explicitly authorized by the project owner.

## 10. Current authorization boundary

Approved: token name/symbol, TON Jetton direction, 1-billion maximum supply, allocation percentages and amounts, and the high-level vesting principles in this document.

Not authorized by this document: mainnet deployment, token minting, token transfers, claims, liquidity provisioning, exchange listing, public sale, investor acceptance, or conversion of Focus Points into TIMEOE.

## 11. Confirmed base-unit arithmetic

At 9 decimals, the fixed maximum supply is exactly 10^18 base units. Every mint path must check `requestedMint <= MAX_SUPPLY_BASE_UNITS - totalSupply` using integer arithmetic, before updating supply. Do not use floating-point token amounts in contract logic. Tests must cover one unit below the cap, exact-cap success, and one base unit above the cap.

## 12. References

- TON Jettons: https://docs.ton.org/standard/tokens/jettons/overview
- Jetton standard (TEP-74): https://github.com/ton-blockchain/TEPs/blob/master/text/0074-jettons-standard.md
- Jetton metadata (TEP-64): https://github.com/ton-blockchain/TEPs/blob/master/text/0064-token-data-standard.md
