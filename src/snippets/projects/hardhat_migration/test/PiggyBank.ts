// [!region setup]
import { expect } from "chai";
import { network } from "hardhat";

const { ethers, networkHelpers } = await network.create();

const LOCK_DURATION = 7 * 24 * 60 * 60;
const ONE_ETHER = ethers.parseEther("1");

async function deployPiggyBank() {
  const [owner, alice] = await ethers.getSigners();
  const piggyBank = await ethers.deployContract("PiggyBank", [LOCK_DURATION]);
  const unlockTime = await piggyBank.unlockTime();

  return { piggyBank, unlockTime, owner, alice };
}

describe("PiggyBank", function () {
  // [!endregion setup]
  // [!region owner]
  it("sets the owner and the unlock time", async function () {
    const { piggyBank, unlockTime, owner } = await networkHelpers.loadFixture(deployPiggyBank);

    expect(await piggyBank.owner()).to.equal(owner.address);
    expect(unlockTime).to.equal((await networkHelpers.time.latest()) + LOCK_DURATION);
  });
  // [!endregion owner]

  // [!region deposit]
  it("accepts a deposit from anyone", async function () {
    const { piggyBank, alice } = await networkHelpers.loadFixture(deployPiggyBank);

    await expect(piggyBank.connect(alice).deposit({ value: ONE_ETHER }))
      .to.emit(piggyBank, "Deposited")
      .withArgs(alice.address, ONE_ETHER);

    expect(await ethers.provider.getBalance(piggyBank)).to.equal(ONE_ETHER);
  });
  // [!endregion deposit]

  // [!region early]
  it("does not let the owner withdraw early", async function () {
    const { piggyBank, unlockTime } = await networkHelpers.loadFixture(deployPiggyBank);

    await expect(piggyBank.withdraw())
      .to.be.revertedWithCustomError(piggyBank, "StillLocked")
      .withArgs(unlockTime);
  });
  // [!endregion early]

  // [!region not_owner]
  it("does not let anyone else withdraw", async function () {
    const { piggyBank, unlockTime, alice } = await networkHelpers.loadFixture(deployPiggyBank);
    await networkHelpers.time.increaseTo(unlockTime);

    await expect(piggyBank.connect(alice).withdraw())
      .to.be.revertedWithCustomError(piggyBank, "OwnableUnauthorizedAccount")
      .withArgs(alice.address);
  });
  // [!endregion not_owner]

  // [!region pays]
  it("pays the owner after the unlock time", async function () {
    const { piggyBank, unlockTime, owner, alice } =
      await networkHelpers.loadFixture(deployPiggyBank);

    await piggyBank.connect(alice).deposit({ value: ONE_ETHER });
    await networkHelpers.time.increaseTo(unlockTime);

    await expect(piggyBank.withdraw()).to.changeEtherBalance(ethers, owner, ONE_ETHER);
  });
  // [!endregion pays]
});
