import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("PiggyBankModule", (m) => {
  const lockDuration = m.getParameter("lockDuration", 7 * 24 * 60 * 60);
  const piggyBank = m.contract("PiggyBank", [lockDuration]);

  return { piggyBank };
});
