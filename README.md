# Explorer Impact Protocol

[![Smart Contract CI](https://github.com)](https://github.com)

> **⚠️ IMPORTANT NOTICE:** This repository (`NatGeo-DAO/Explorer-Impact-Protocol`) is an **independent, non-commercial open-source technical sandbox** and reference architecture. It is **not** affiliated with, sponsored by, endorsed by, or operated by the National Geographic Society, National Geographic Partners LLC, or The Walt Disney Company. See [DISCLAIMER.md](./DISCLAIMER.md) for full legal details and trademark stewardship terms.

---

## Overview

**Explorer Impact Protocol** is a modular **"Web2.5" decentralized governance, provenance, and conservation telemetry sandbox** designed for cultural institutions, science museums, and environmental nonprofits.

It demonstrates how institutions can deploy wallet-free visitor credentials, C2PA-compatible field data provenance, participatory micro-grants, and milestone-based conservation escrows—integrating cleanly with existing cloud stacks (`Auth0`, `AWS`, and `Google Earth Engine` geospatial pipelines) without exposing end-users to crypto complexity or speculative tokens.

---

## Core Architecture

```text
[Museum Visitor Mobile / Exhibit Kiosk]
       │  (Passkey / Auth0 Login — Zero Crypto Wallet UX)
       ▼
[Managed RPC Gateway & ERC-4337 Paymaster]  <-- Sponsored Gas & Allowlist
       │
       ├──► [ExplorerPassSBT.sol]          (Non-transferable Soulbound visitor/Explorer pass)
       ├──► [NatGeoSubdomainResolver.sol]  (Human-readable L2 sandbox handle resolution)
       ├──► [QuadraticGrantPool.sol]       (1-Pass-1-Voter exhibit micro-grant allocation)
       └──► [MilestoneEscrow.sol]          (Scientific oracle-gated conservation escrows)
```

---

## Repository Structure & Modules

### 1. Smart Contracts (`/contracts`)
* **[ExplorerPassSBT.sol](./contracts/ExplorerPassSBT.sol)** — ERC-721 Soulbound Token (SBT) issuing non-transferable digital credentials mapped to human-readable sandbox handles (e.g., `alex.explorer-demo`). Designed for gasless minting via ERC-4337 Passkeys or `Auth0` OIDC claims.
* **[NatGeoSubdomainResolver.sol](./contracts/NatGeoSubdomainResolver.sol)** — Modular L2 subdomain registry mapping human-readable handles (`okavango.natgeo`, `alex.explorer-demo`) to smart-contract escrows, verified Explorer addresses, and content provenance metadata.
* **[QuadraticGrantPool.sol](./contracts/QuadraticGrantPool.sol)** — Sybil-resistant exhibit voting contract where each verified pass holder allocates 100 non-monetary Impact Credits across vetted research projects using quadratic weighting ($\text{Vote Power} = \lfloor\sqrt{\text{Credits}}\rfloor$).
* **[MilestoneEscrow.sol](./contracts/MilestoneEscrow.sol)** — Auditable stablecoin conservation treasury that locks philanthropic matching funds and releases tranches only after designated scientific verifiers sign satellite or field telemetry attestations.

### 2. RPC Gateway & Gas Sponsorship (`/rpc-gateway`)
* **[paymaster-config.json](./rpc-gateway/paymaster-config.json)** — ERC-4337 gas sponsorship rules and strict contract selector allowlists ensuring zero transaction fees for museum visitors and field researchers.
* **[endpoint-routing.ts](./rpc-gateway/endpoint-routing.ts)** — Custom TypeScript JSON-RPC middleware resolving `*.natgeo` / `*.explorer-demo` handles and enforcing policy guardrails before forwarding calls to Base Sepolia.

### 3. Frontend Progressive Web Apps (`/frontend-pwa`)
* **[Mobile Visitor App](./frontend-pwa/mobile-visitor-app/README.md)** — Specification for the QR-triggered mobile PWA enabling WebAuthn Passkey onboarding, C2PA exhibit verification, and quadratic micro-grant voting.
* **[Museum Wall Dashboard](./frontend-pwa/museum-wall-dashboard/README.md)** — Specification for the live exhibit kiosk and telemetry wall displaying real-time grant momentum and verified conservation escrow milestones.

### 4. Institutional & Governance Documentation (`/docs`)
* **[EXECUTIVE_BRIEF.md](./docs/EXECUTIVE_BRIEF.md)** — Legal and strategic rationale for institutional namespace stewardship, brand protection, and the standing **$0 unconditional transfer** of the `.natgeo` Web3 TLD to the National Geographic Society.
* **[TECHNICAL_INTEGRATION_BRIEF.md](./docs/TECHNICAL_INTEGRATION_BRIEF.md)** — Architectural blueprint showing how `Auth0`, `Marapp` (Google Earth Engine), and `Exploration Technology Lab` sensor telemetry connect to verifiable on-chain provenance.
* **[JV_GOVERNANCE_CHARTER.md](./docs/JV_GOVERNANCE_CHARTER.md)** — Governance and role allocation framework between **America BioHealth Partners** and its incoming Web3 development and consulting partner.
* **[COMPLIANCE_FRAMEWORK.md](./docs/COMPLIANCE_FRAMEWORK.md)** — Regulatory and U.S. 501(c)(3) nonprofit compliance guardrails ensuring zero speculative tokens and full fiduciary oversight.

---

## Quickstart (Local Build & Test)

```bash
# 1. Install dependencies
npm install

# 2. Compile Solidity contracts
npm run compile

# 3. Run Hardhat unit test suite
npm test

# 4. Deploy to Base Sepolia testnet (configure .env first)
cp .env.example .env
npm run deploy:sepolia
```

---

## Compliance & Design Guardrails

* **Zero Speculative Tokens:** No tradable governance tokens, secondary NFT markets, or fundraising mechanisms exist anywhere in this codebase.
* **Nonprofit-Compatible Governance:** Public quadratic voting informs community micro-grants while scientific peer review (`SCIENTIFIC_ORACLE_ROLE`) governs milestone fund releases.
* **Standing $0 Transfer Commitment:** See [DISCLAIMER.md](./DISCLAIMER.md) regarding the non-commercial stewardship of `.natgeo`.

## License

Released under the **MIT License** for open-source research, educational, and architectural evaluation.

