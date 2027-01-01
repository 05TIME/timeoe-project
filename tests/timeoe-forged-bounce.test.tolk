import "@acton/emulation/network"
import "@acton/emulation/testing"
import "@acton/testing/expect"
import "@acton/types/message"
import "test-utils"
import "../contracts/messages"
import "../wrappers/JettonMinter.gen"
import "../wrappers/JettonWallet.gen"
import "../wrappers/utils"

fun forgedBounceBody(amount: coins): cell {
    return beginCell()
        .storeUint(0xffffffff, 32)
        .storeSlice(
            InternalTransferStep {
                queryId: 0,
                jettonAmount: amount,
                transferInitiator: null,
                sendExcessesTo: null,
                forwardTonAmount: 0,
                forwardPayload: makeTinyForwardPayload(),
            }
            .toCell()
            .beginParse(),
        )
        .endCell();
}

get fun `test TIMEOE ordinary minter message with forged bounce prefix cannot reduce supply`() {
    val (minter, admin, outsider) = setupTest(grams("5"));
    val supplyBefore = minter.getTotalSupply();
    val forged = createMessage({
        bounce: false,
        value: grams("0.2"),
        dest: minter.address,
        body: forgedBounceBody(grams("2")),
    });
    testing.processSingleTraceStep(outsider.address, forged);
    expect(minter.getTotalSupply()).toEqual(supplyBefore);
}

get fun `test TIMEOE ordinary wallet message with forged bounce prefix cannot increase balance`() {
    val (minter, admin, _) = setupTest();
    val wallet = mintTo(minter, admin, admin.address, grams("5"));
    val balanceBefore = wallet.getJettonBalance();
    val forged = createMessage({
        bounce: false,
        value: grams("0.2"),
        dest: wallet.address,
        body: forgedBounceBody(grams("2")),
    });
    testing.processSingleTraceStep(admin.address, forged);
    expect(wallet.getJettonBalance()).toEqual(balanceBefore);
}
