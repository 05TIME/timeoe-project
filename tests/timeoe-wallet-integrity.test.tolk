import "@acton/emulation/network"
import "@acton/emulation/testing"
import "@acton/testing/expect"
import "test-utils"
import "../contracts/messages"
import "../wrappers/JettonMinter.gen"
import "../wrappers/JettonWallet.gen"
import "../wrappers/utils"

get fun `test TIMEOE wallet address derivation is stable`() {
    val (minter, admin, _) = setupTest();
    val first = minter.getWalletAddress(admin.address);
    val second = userWallet(minter, admin.address).address;
    expect(first).toEqual(second);
}

get fun `test TIMEOE transfer preserves aggregate supply`() {
    val (minter, admin, recipient) = setupTest();
    val senderWallet = mintTo(minter, admin, admin.address, grams("20"));
    val receiverWallet = userWallet(minter, recipient.address);
    val supplyBefore = minter.getTotalSupply();
    val transfer = senderWallet.sendAskToTransfer(
        admin.address,
        1,
        grams("5"),
        recipient.address,
        admin.address,
        null,
        0,
        PayloadInline { value: makeTinyForwardPayload() },
    );
    expect(transfer).toHaveSuccessfulTx<AskToTransfer>({
        from: admin.address,
        to: senderWallet.address,
    });
    expect(senderWallet.getJettonBalance()).toEqual(grams("15"));
    expect(receiverWallet.getJettonBalance()).toEqual(grams("5"));
    expect(minter.getTotalSupply()).toEqual(supplyBefore);
}

get fun `test TIMEOE burn reduces wallet balance and total supply equally`() {
    val (minter, admin, _) = setupTest();
    val wallet = mintTo(minter, admin, admin.address, grams("10"));
    val supplyBefore = minter.getTotalSupply();
    val burn = wallet.sendAskToBurn(
        admin.address,
        2,
        grams("3"),
        admin.address,
        null,
    );
    expect(burn).toHaveSuccessfulTx<AskToBurn>({
        from: admin.address,
        to: wallet.address,
    });
    expect(wallet.getJettonBalance()).toEqual(grams("7"));
    expect(minter.getTotalSupply()).toEqual(supplyBefore - grams("3"));
}

get fun `test TIMEOE metadata cannot be changed after initialization`() {
    val (minter, admin, _) = setupTest();
    val original = minter.getContent();
    val attempted = buildTestMetadata("ipfs://attacker/metadata.json");
    val result = minter.sendChangeMetadata(admin.address, attempted);
    expect(result).toHaveFailedTx<ChangeMinterMetadata>({
        from: admin.address,
        to: minter.address,
    });
    expect(minter.getContent().hash()).toEqual(original.hash());
}

get fun `test TIMEOE privileged code upgrade message is rejected`() {
    val (minter, admin, _) = setupTest();
    val supplyBefore = minter.getTotalSupply();
    val result = minter.sendUpgrade(admin.address, beginCell().endCell(), beginCell().endCell());
    expect(result).toHaveFailedTx<UpgradeMinterCode>({
        from: admin.address,
        to: minter.address,
    });
    expect(minter.getTotalSupply()).toEqual(supplyBefore);
    expect(minter.getAdminAddress()).toEqual(admin.address);
}
