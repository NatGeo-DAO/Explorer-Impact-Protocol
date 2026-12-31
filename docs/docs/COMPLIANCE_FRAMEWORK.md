# Institutional & 501(c)(3) Compliance Framework

## 1. Purpose
Cultural institutions and U.S. 501(c)(3) nonprofits face strict legal requirements regarding fiduciary oversight, securities laws, donor restrictions, and trademark protection. This document outlines the technical guardrails built into **Explorer Impact Protocol** to satisfy corporate legal and compliance reviews.

## 2. Core Legal & Regulatory Guardrails

1. **Zero Tradable Tokens or Securities:**
   * The protocol issues **zero** fungible governance tokens, reward coins, or transferable NFTs.
   * `ExplorerPassSBT.sol` enforces strict non-transferability (`SoulboundTransferDisabled`), eliminating secondary market speculation.
2. **Fiduciary & Scientific Oversight Preserved:**
   * Public visitor voting (`QuadraticGrantPool.sol`) uses non-monetary Impact Credits to inform community grant allocations, while actual disbursement of escrowed philanthropic funds (`MilestoneEscrow.sol`) remains gated behind peer-reviewed scientific verification (`SCIENTIFIC_ORACLE_ROLE`) and institutional treasury controls (`TREASURY_ADMIN_ROLE`).
3. **Zero Crypto Custody or Wallet Friction for End-Users:**
   * Visitors and educators authenticate via standard WebAuthn Passkeys or `Auth0` OIDC sessions, never handling private keys, seed phrases, or cryptocurrency balances.
4. **Strict Trademark Separation:**
   * All production contracts are TLD-agnostic and deployable under neutral institutional namespaces. The `.natgeo` string is maintained strictly as a non-commercial sandbox reference with a standing **$0 unconditional transfer** to the National Geographic Society.
