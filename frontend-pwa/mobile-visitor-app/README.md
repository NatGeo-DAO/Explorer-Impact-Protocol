# Mobile Visitor App (QR-Triggered PWA)

## Overview
A zero-install, mobile-first Progressive Web App triggered when a museum guest scans an exhibit QR code. Designed for **100% wallet-free onboarding** via WebAuthn Passkeys and sponsored gas.

## Visitor User Flow
1. **QR Scan & Passkey Auth:** Guest scans an exhibit placard QR code and authenticates with FaceID / TouchID / Google Passkey (ERC-4337 smart wallet created automatically in the background).
2. **Instant Credential Mint:** Backend issuer calls `ExplorerPassSBT.issuePass()` via the sponsored Paymaster, assigning a non-transferable handle (`visitor-1042.explorer-demo`).
3. **C2PA Media & Telemetry Verification:** Guest taps any exhibit photo or specimen to inspect its cryptographic capture hash and field researcher attribution.
4. **Quadratic Micro-Grant Ballot:** Guest allocates 100 non-monetary Impact Credits across active conservation projects (`QuadraticGrantPool.castBallot()`).

## Recommended Frontend Stack
* **Framework:** Next.js / React + TypeScript + Tailwind CSS
* **Embedded Passkey Auth:** Privy, Dynamic, or Coinbase Smart Wallet SDK
* **Chain Client:** `viem` + `wagmi` pointed at `rpc-gateway`
