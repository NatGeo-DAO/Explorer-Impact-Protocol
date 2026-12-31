import { expect } from "chai";
import { ethers } from "hardhat";
import {
  ExplorerPassSBT,
  QuadraticGrantPool,
  MilestoneEscrow,
} from "../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";

describe("Explorer Impact Protocol — Sandbox Suite", function () {
  let admin: SignerWithAddress;
  let oracle: SignerWithAddress;
  let visitor1: SignerWithAddress;
  let visitor2: SignerWithAddress;
  let grantee: SignerWithAddress;

  let passSBT: ExplorerPassSBT;
  let grantPool: QuadraticGrantPool;
  let escrow: MilestoneEscrow;

  beforeEach(async function () {
    [admin, oracle, visitor1, visitor2, grantee] = await ethers.getSigners();

    // 1. Deploy Soulbound Pass contract
    const PassFactory = await ethers.getContractFactory("ExplorerPassSBT");
    passSBT = await PassFactory.deploy(admin.address, admin.address);
    await passSBT.waitForDeployment();

    // 2. Deploy Quadratic Grant Pool contract
    const PoolFactory = await ethers.getContractFactory("QuadraticGrantPool");
    grantPool = await PoolFactory.deploy(
      await passSBT.getAddress(),
      "Museum of Exploration — Sandbox Round 1",
      admin.address
    );
    await grantPool.waitForDeployment();

    // 3. Deploy Mock ERC-20 Token & Milestone Escrow for testing fund releases
    const MockERC20 = await ethers.getContractFactory("MilestoneEscrow");
    // Using a lightweight inline mock token via Hardhat if needed; here we deploy a standard ERC20 mock
    const TestTokenFactory = await ethers.getContractFactory("TestUSDC");
    const testUSDC = await TestTokenFactory.deploy();
    await testUSDC.waitForDeployment();

    const EscrowFactory = await ethers.getContractFactory("MilestoneEscrow");
    escrow = await EscrowFactory.deploy(
      await testUSDC.getAddress(),
      grantee.address,
      "okavango.natgeo",
      admin.address,
      oracle.address
    );
    await escrow.waitForDeployment();

    // Fund escrow with 10,000 test USDC (6 decimals) and add a milestone
    const trancheAmount = ethers.parseUnits("10000", 6);
    await testUSDC.mint(admin.address, trancheAmount);
    await testUSDC.approve(await escrow.getAddress(), trancheAmount);
    await escrow.depositFunds(trancheAmount);
    await escrow.addMilestone(
      "Verify 500-hectare reforestation via Marapp Earth Engine oracle",
      trancheAmount
    );

    // Register 2 grant candidates
    await grantPool.addCandidate(
      "Okavango Biodiversity Telemetry",
      "okavango.natgeo",
      await escrow.getAddress()
    );
    await grantPool.addCandidate(
      "Deep Sea Benthic Dropcam Expedition",
      "pristine-seas.natgeo",
      grantee.address
    );
  });

  describe("ExplorerPassSBT (Soulbound Visitor & Explorer Credentials)", function () {
    it("issues a non-transferable credential mapped to a unique handle", async function () {
      await passSBT.issuePass(
        visitor1.address,
        "alex.explorer-demo",
        "ipfs://QmSandboxPassMetadata"
      );

      expect(await passSBT.balanceOf(visitor1.address)).to.equal(1);
      expect(await passSBT.credentialHandle(1)).to.equal("alex.explorer-demo");
    });

    it("prevents peer-to-peer transfers (Soulbound enforcement)", async function () {
      await passSBT.issuePass(
        visitor1.address,
        "alex.explorer-demo",
        "ipfs://QmSandboxPassMetadata"
      );

      await expect(
        passSBT
          .connect(visitor1)
          .transferFrom(visitor1.address, visitor2.address, 1)
      ).to.be.revertedWithCustomError(passSBT, "SoulboundTransferDisabled");
    });

    it("blocks duplicate handles or issuing multiple passes to one wallet", async function () {
      await passSBT.issuePass(
        visitor1.address,
        "alex.explorer-demo",
        "ipfs://QmSandboxPassMetadata"
      );

      await expect(
        passSBT.issuePass(
          visitor2.address,
          "alex.explorer-demo",
          "ipfs://QmSandboxPassMetadata2"
        )
      ).to.be.revertedWithCustomError(passSBT, "HandleAlreadyTaken");

      await expect(
        passSBT.issuePass(
          visitor1.address,
          "alex2.explorer-demo",
          "ipfs://QmSandboxPassMetadata2"
        )
      ).to.be.revertedWithCustomError(passSBT, "RecipientAlreadyHasPass");
    });
  });

  describe("QuadraticGrantPool (Participatory Micro-Grant Voting)", function () {
    it("computes quadratic vote weights accurately and blocks double voting", async function () {
      await passSBT.issuePass(
        visitor1.address,
        "visitor1.explorer-demo",
        "ipfs://QmMeta1"
      );

      // Allocate 64 credits to Candidate 0 (sqrt = 8) and 36 credits to Candidate 1 (sqrt = 6)
      await grantPool.connect(visitor1).castBallot([64, 36]);

      const cand0 = await grantPool.candidates(0);
      const cand1 = await grantPool.candidates(1);

      expect(cand0.totalQuadraticVotes).to.equal(8);
      expect(cand1.totalQuadraticVotes).to.equal(6);

      // Second ballot from the same pass must revert
      await expect(
        grantPool.connect(visitor1).castBallot([50, 50])
      ).to.be.revertedWithCustomError(grantPool, "PassAlreadyVoted");
    });

    it("rejects ballots exceeding the 100-credit visitor budget or without a pass", async function () {
      await passSBT.issuePass(
        visitor1.address,
        "visitor1.explorer-demo",
        "ipfs://QmMeta1"
      );

      await expect(
        grantPool.connect(visitor1).castBallot([80, 30])
      ).to.be.revertedWithCustomError(grantPool, "CreditBudgetExceeded");

      await expect(
        grantPool.connect(visitor2).castBallot([50, 50])
      ).to.be.revertedWithCustomError(grantPool, "InvalidPassHolder");
    });
  });

  describe("MilestoneEscrow (Scientific Oracle-Gated Conservation Treasury)", function () {
    it("blocks fund release until the scientific oracle attests to the milestone", async function () {
      // Attempt release before verification -> must fail
      await expect(escrow.releaseTranche(0)).to.be.revertedWithCustomError(
        escrow,
        "MilestoneNotVerified"
      );

      // Scientific oracle signs telemetry attestation hash
      const telemetryHash = ethers.keccak256(
        ethers.toUtf8Bytes("marapp-gee-reforestation-report-2027-q1")
      );
      await escrow.connect(oracle).attestMilestone(0, telemetryHash);

      // Now treasury admin releases funds to grantee
      await escrow.releaseTranche(0);

      const milestone = await escrow.milestones(0);
      expect(milestone.verified).to.be.true;
      expect(milestone.released).to.be.true;
    });
  });
});
