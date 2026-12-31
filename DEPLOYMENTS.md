# Network Deployments & Verification Registry

## 1. Overview
This file tracks live public testnet deployments for **`Explorer-Impact-Protocol`** (`NatGeo-DAO/Explorer-Impact-Protocol`). All contracts are deployed exclusively on **Base Sepolia** (`Chain ID: 84532`) for non-commercial architectural evaluation, cryptographic provenance testing, and gasless ERC-4337 integration demos.

* **Network:** Base Sepolia Testnet (`Chain ID: 84532`)
* **Block Explorer:** [Base Sepolia Basescan](https://basescan.org)
* **Settlement Test Asset:** Base Sepolia Testnet USDC (`0x036CbD53842c5426634e7929541eC2318f3dCF7e`)
* **Stewardship / Deployer Reference:** `viktoronald.base.eth` (`0x465...2709`)

---

## 2. Base Sepolia Contract Addresses (`v0.1.0-sandbox`)

| Contract / Module | Sandbox Handle / Role | Deployed Address (Base Sepolia) | Verification Status |
| :--- | :--- | :--- | :--- |
| **`ExplorerPassSBT`** | Soulbound Visitor & Explorer Credential (`EXPASS`) | `0x[Pending_Run_npm_run_deploy:sepolia]` | [View on Basescan](https://basescan.org) |
| **`NatGeoSubdomainResolver`** | L2 Subdomain & Telemetry Handle Registry | `0x[Pending_Run_npm_run_deploy:sepolia]` | [View on Basescan](https://basescan.org) |
| **`QuadraticGrantPool`** | Museum Exhibit Micro-Grant Voting Pool | `0x[Pending_Run_npm_run_deploy:sepolia]` | [View on Basescan](https://basescan.org) |
| **`MilestoneEscrow` #1** | `okavango.natgeo` (Watershed Biodiversity Telemetry) | `0x[Pending_Run_npm_run_deploy:sepolia]` | [View on Basescan](https://basescan.org) |
| **`MilestoneEscrow` #2** | `pristine-seas.natgeo` (Deep Sea Benthic Lander) | `0x[Pending_Run_npm_run_deploy:sepolia]` | [View on Basescan](https://basescan.org) |
| **`MilestoneEscrow` #3** | `atlantic-forest.natgeo` (Marapp Earth Engine Oracle) | `0x[Pending_Run_npm_run_deploy:sepolia]` | [View on Basescan](https://basescan.org) |

---

## 3. Sample Reference Transactions (Testnet Demo Flow)

Once deployed via `npm run deploy:sepolia`, record the resulting transaction hashes below so reviewers can inspect the complete Web2.5 lifecycle directly on Basescan:

1. **Gasless Visitor Pass Issuance (`ExplorerPassSBT.issuePass`):**
   * **Action:** Mints non-transferable Soulbound credential `visitor-1042.explorer-demo` to an ERC-4337 smart wallet.
   * **Tx Hash:** `0x[Insert_Tx_Hash]`
2. **Participatory Quadratic Ballot (`QuadraticGrantPool.castBallot`):**
   * **Action:** Allocates 100 Impact Credits (`[64, 36, 0]`) across conservation candidates (`sqrt` weighted).
   * **Tx Hash:** `0x[Insert_Tx_Hash]`
3. **Scientific Oracle Milestone Attestation (`MilestoneEscrow.attestMilestone`):**
   * **Action:** Signs SHA-256 telemetry attestation hash (`marapp-gee-reforestation-report-2027-q1`) unlocking tranche release.
   * **Tx Hash:** `0x[Insert_Tx_Hash]`

---

## 4. How to Deploy & Verify Your Own Instance

Any engineer or auditor can reproduce the full Base Sepolia deployment in under two minutes:

```bash
# 1. Configure environment variables
cp .env.example .env
# Add BASE_SEPOLIA_RPC_URL, DEPLOYER_PRIVATE_KEY (funded with Base Sepolia ETH), and BASESCAN_API_KEY

# 2. Deploy all contracts and register initial museum grant candidates
npm run deploy:sepolia

# 3. Verify source code on Base Sepolia Basescan
npx hardhat verify --network baseSepolia <DEPLOYED_CONTRACT_ADDRESS> <CONSTRUCTOR_ARGS>
```
