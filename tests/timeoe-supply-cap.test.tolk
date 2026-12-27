import "@acton/emulation/network"
import "@acton/emulation/testing"
import "@acton/testing/expect"
import "test-utils"
import "../contracts/errors"
import "../contracts/messages"
import "../wrappers/JettonMinter.gen"
import "../wrappers/utils"

const TIMEOE_MAX_SUPPLY = 1_000_000_000_000_000_000

get fun `test TIMEOE exact cap boundary succeeds`() {
    val (minter, admin, _) = setupTest(TIMEOE_MAX_SUPPLY - 1);
    val recipient = testing.treasury("cap-recipient");
    val result = minter.sendMint(admin.address, recipient.address, 1, grams("0.05"), grams("0.3"));
    expect(result).toHaveSuccessfulTx<MintNewJettons>({ from: admin.address, to: minter.address });
    expect(minter.getTotalSupply()).toEqual(TIMEOE_MAX_SUPPLY);
}

get fun `test TIMEOE mint above cap is rejected without changing supply`() {
    val (minter, admin, _) = setupTest(TIMEOE_MAX_SUPPLY - 1);
    val recipient = testing.treasury("over-cap-recipient");
    val result = minter.sendMint(admin.address, recipient.address, 2, grams("0.05"), grams("0.3"));
    expect(
        result,
    ).toHaveFailedTx<MintNewJettons>({ from: admin.address, to: minter.address, exitCode: ERROR_SUPPLY_CAP_REACHED });
    expect(minter.getTotalSupply()).toEqual(TIMEOE_MAX_SUPPLY - 1);
}

get fun `test TIMEOE non-admin cannot mint`() {
    val (minter, _, outsider) = setupTest();
    val recipient = testing.treasury("unauthorized-mint-recipient");
    val result = minter.sendMint(
        outsider.address,
        recipient.address,
        1,
        grams("0.05"),
        grams("0.3"),
    );
    expect(
        result,
    ).toHaveFailedTx<MintNewJettons>({ from: outsider.address, to: minter.address, exitCode: ERROR_NOT_OWNER });
    expect(minter.getTotalSupply()).toEqual(0);
}

get fun `test TIMEOE dropping admin permanently closes minting`() {
    val (minter, admin, _) = setupTest();
    val dropResult = minter.sendDropAdmin(admin.address);
    expect(
        dropResult,
    ).toHaveSuccessfulTx<DropMinterAdmin>({ from: admin.address, to: minter.address });
    expect(minter.getAdminAddress()).toEqual(null);
    val recipient = testing.treasury("closed-mint-recipient");
    val mintResult = minter.sendMint(
        admin.address,
        recipient.address,
        1,
        grams("0.05"),
        grams("0.3"),
    );
    expect(
        mintResult,
    ).toHaveFailedTx<MintNewJettons>({ from: admin.address, to: minter.address, exitCode: ERROR_NOT_OWNER });
    expect(minter.getTotalSupply()).toEqual(0);
}
