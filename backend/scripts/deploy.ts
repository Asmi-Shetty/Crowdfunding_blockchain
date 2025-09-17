import { ethers } from "hardhat";

async function main() {
  const Crowdfunding = await ethers.getContractFactory("Crowdfunding");
  const crowdfunding = await Crowdfunding.deploy();

  await crowdfunding.waitForDeployment();

  console.log(`✅ Crowdfunding deployed at: ${crowdfunding.target}`);
}

// Run main and handle errors
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
