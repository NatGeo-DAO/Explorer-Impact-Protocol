# Security Policy & Cryptographic Architecture Controls

## 1. Scope & Sandbox Status
The **`Explorer-Impact-Protocol`** repository (`NatGeo-DAO/Explorer-Impact-Protocol`) is an open-source reference architecture designed for public EVM testnets (Base Sepolia) and institutional architectural review. 

* **No Mainnet Custodial Funds:** No production philanthropic endowments, user deposits, or tradable tokens are held by contracts in this repository.
* **Audited Primitive Inheritance:** All Solidity contracts (`^0.8.28`) inherit directly from **OpenZeppelin Contracts v5.x** (`AccessControl`, `ERC721`, `SafeERC20`, and `ReentrancyGuard`) rather than custom cryptographic primitives.

---

## 2. Cryptographic & Key Management Controls

To align with enterprise cloud security architectures (such as **HashiCorp Vault**, **AWS KMS**, and **Auth0** OIDC identity tenants), this reference architecture enforces strict separation of privileges:

| Role / Component | Security Control | Production Institutional Standard |
| :--- | :--- | :--- |
| **`DEFAULT_ADMIN_ROLE` & `TREASURY_ADMIN_ROLE`** | Controls role assignments, milestone definitions, and escrow tranche releases. | Must be assigned exclusively to an institutional multi-signature wallet (e.g., **Safe** 3-of-5) or Hardware Security Module (HSM)—never a single EOA key. |
| **`SCIENTIFIC_ORACLE_ROLE`** | Attests to satellite (`Marapp` / Google Earth Engine) and field sensor milestones. | Signing keys isolated inside **AWS KMS** or **HashiCorp Vault** with automated CI/CD attestation pipelines. |
| **`ISSUER_ROLE` (Gasless Paymaster)** | Mints non-transferable `ExplorerPassSBT` credentials via ERC-4337 Account Abstraction. | Rate-limited via `paymaster-config.json` selector allowlists and gated behind verified **Auth0** or museum ticketing sessions. |
| **Soulbound Enforcement (`ExplorerPassSBT`)** | Overrides `_update` to revert on any non-mint/non-burn transfer (`SoulboundTransferDisabled`). | Eliminates secondary market attack surfaces, phishing approvals, and unauthorized credential transfers. |

---

## 3. Supported Versions

| Version | Branch / Tag | Security Support Status |
| :--- | :--- | :--- |
| `0.1.x-sandbox` | `main` | Active reference maintenance & CI testing |

---

## 4. Reporting a Vulnerability

We welcome responsible security reviews from smart-contract auditors, cryptographic researchers, and institutional security teams.

* **Do Not Open Public Issues for Vulnerabilities:** If you discover a potential smart-contract flaw, RPC gateway bypass, or dependency vulnerability, please do **not** disclose it in a public GitHub Issue.
* **Private Disclosure Contact:** Send a detailed report (including reproduction steps, affected contract/file, and impact assessment) to **`natgeo@mailfence.com`** with the subject line `[SECURITY] Explorer-Impact-Protocol`.
* **Response Timeline:** We aim to acknowledge vulnerability reports within **48 hours** and publish patched reference code and regression tests promptly.
