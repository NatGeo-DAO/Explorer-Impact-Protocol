# Museum Wall Telemetry & Escrow Dashboard

## Overview
A real-time public display designed for museum exhibit walls and digital kiosks. It visualizes live visitor micro-grant voting alongside auditable conservation treasury milestones without exposing raw cryptographic complexity.

## Display Modules
1. **Live Quadratic Grant Leaderboard:** Reads `QuadraticGrantPool.candidates()` in real time to show community vote momentum across field projects.
2. **Conservation Escrow Progress Bars:** Queries `MilestoneEscrow` balances and milestone statuses (`verified` vs. `released`) for projects like `okavango.natgeo` and `pristine-seas.natgeo`.
3. **Satellite & Sensor Verification Feed:** Displays timestamped SHA-256 attestation hashes from `Marapp` / Google Earth Engine pipelines and field dropcam deployments.
