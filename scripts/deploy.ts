import { ethers } from "hardhat";

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying Explorer Impact Protocol Sandbox with account:", deployer.address);

  // Base Sepolia official testnet USDC address (replace if deploying to another network)
  const BASE_SEPOLIA_USDC = "0x036CbD53842c5426634e7929541eC2318f3dCF7e";

  // 1. Deploy ExplorerPassSBT (Soulbound Visitor & Explorer Credential)
  const ExplorerPassSBT = await ethers.getContractFactory("ExplorerPassSBT");
  const passSBT = await ExplorerPassSBT.deploy(deployer.address, deployer.address);
  await passSBT.waitForDeployment();
  const passAddress = await passSBT.getAddress();
  console.log("1. ExplorerPassSBT deployed to:", passAddress);

  // 2. Deploy QuadraticGrantPool (Museum Exhibit Micro-Grant Voting)
  const QuadraticGrantPool = await ethers.getContractFactory("QuadraticGrantPool");
  const grantPool = await QuadraticGrantPool.deploy(
    passAddress,
    "Museum of Exploration — Q1 2027 Conservation Micro-Grants",
    deployer.address
  );
  await grantPool.waitForDeployment();
  const poolAddress = await grantPool.getAddress();
  console.log("2. QuadraticGrantPool deployed to:", poolAddress);

  // 3. Deploy Sample MilestoneEscrow Contracts for 3 Vetted Field Initiatives
  const MilestoneEscrow = await ethers.getContractFactory("MilestoneEscrow");

  const projects = [
    {
      name: "Okavango Watershed Biodiversity Telemetry",
      handle: "okavango.natgeo",
      grantee: deployer.address, // Placeholder grantee wallet for testnet demo
      milestoneTitle: "Deploy 25 acoustic & water-quality sensors with C2PA signing",
      amount: ethers.parseUnits("15000", 6), // 15,000 USDC
    },
    {
      name: "Deep Sea Benthic Lander Expedition — West Africa",
      handle: "pristine-seas.natgeo",
      grantee: deployer.address,
      milestoneTitle: "Complete 40 deep-sea dropcam deployments & open dataset release",
      amount: ethers.parseUnits("25000", 6), // 25,000 USDC
    },
    {
      name: "Atlantic Forest Corridor BioHealth Monitoring",
      handle: "atlantic-forest.natgeo",
      grantee: deployer.address,
      milestoneTitle: "Verify 500-hectare reforestation via Marapp Earth Engine oracle",
      amount: ethers.parseUnits("10000", 6), // 10,000 USDC
    },
  ];

  for (const project of projects) {
    const escrow = await MilestoneEscrow.deploy(
      BASE_SEPOLIA_USDC,
      project.grantee,
      project.handle,
      deployer.address,
      deployer.address // Scientific oracle verifier role for testnet demo
    );
    await escrow.waitForDeployment();
    const escrowAddress = await escrow.getAddress();

    // Add initial milestone to the escrow
    const addMilestoneTx = await escrow.addMilestone(project.milestoneTitle, project.amount);
    await addMilestoneTx.wait();

    // Register the project inside QuadraticGrantPool
    const addCandidateTx = await grantPool.addCandidate(
      project.name,
      project.handle,
      escrowAddress
    );
    await addCandidateTx.wait();

    console.log(`3. Registered [${project.handle}] -> Escrow: ${escrowAddress}`);
  }

  console.log("\nDeployment complete! Ready for Base Sepolia verification & PWA integration.");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
