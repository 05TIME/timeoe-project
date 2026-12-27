# TIMEOE TON Jetton Bounce-Handling Security Notes

Status: engineering rationale; not an independent audit or formal verification.

## Scope

TIMEOE uses the pinned TON Core Acton Jetton v2.1 bounce-handling pattern in:
- `contracts/JettonMinter.tolk`
- `contracts/JettonWallet.tolk`

The minter restores the previously reserved Jetton supply when its outbound mint `InternalTransferStep` bounces. A wallet restores its previously debited balance when an outbound `InternalTransferStep` or `BurnNotificationForMinter` bounces.

## Authentication boundary

These handlers are reached through Acton's `onBouncedMessage(InMessageBounced)`, not through the ordinary `onInternalMessage(InMessage)` dispatcher. TON's message envelope carries a protocol-level `bounced` bit; validators rewrite the source address and bounced flag on internal messages. A caller cannot authenticate itself merely by placing the `0xffffffff` bounce prefix in an ordinary message body.

Accordingly:
- Do not route ordinary internal messages with a body beginning `0xffffffff` into bounce accounting.
- Parse only the exact outbound message opcodes for which this contract made a balance/supply debit.
- Keep the bounce-enabled outbound message construction paired with the corresponding rollback handler.
- Treat `InMessageBounced.senderAddress` as the protocol-authenticated source of the bounced message, useful for tracing and tests; do not confuse a body prefix alone with proof of a bounce.
- If a future change introduces an alternate message path, new bounce opcode, or custom bounce format, re-evaluate the source and debit relationship before adding it to the accepted bounce union.

## Current implementation checks

- Minter bounce handler accepts the bounced `InternalTransferStep` used by mint delivery and reverses the reserved supply amount.
- Wallet bounce handler accepts `InternalTransferStep` and `BurnNotificationForMinter`, reversing the wallet debit.
- Wallet incoming transfer and minter burn-notification handlers independently authenticate their normal message senders using the deterministic Jetton wallet address.
- Regression tests cover mint-bounce supply restoration, transfer-bounce wallet restoration, and burn-notification-bounce wallet restoration.

## Required before production

1. Add adversarial emulator tests proving an ordinary internal message with a forged `0xffffffff` body cannot invoke bounce accounting.
2. Verify malformed/truncated/unsupported bounced bodies fail closed and leave state unchanged.
3. Verify repeated/duplicate bounce delivery cannot create extra supply or wallet balance (including protocol-level constraints).
4. Confirm the pinned Acton runtime's `InMessageBounced` mapping and bounce envelope behavior against the exact toolchain version used in CI.
5. Obtain an independent TON smart-contract security review of the final source and generated artifacts.

## References

- Acton Tolk standard library: `InMessageBounced` and `bouncedBody` are the input to `onBouncedMessage`: https://ton-blockchain.github.io/acton/docs/tolk_standard_library/common
- TON execution phases: bounced flag is set and bounce body begins with `0xffffffff`: https://docs.ton.org/foundations/phases
- TON smart-contract guidelines: bounced messages are protocol-generated and contracts should branch on the bounced flag before parsing an ordinary opcode: https://github.com/ton-blockchain/ton/blob/master/doc/smc-guidelines.txt

Passing CI and these notes do not constitute a security audit, formal verification, or authorization to deploy or issue TIMEOE.
