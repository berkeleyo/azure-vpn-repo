# OVERVIEW

This repository documents a production‑grade **Azure Point‑to‑Site (P2S) VPN** rollout for laptops (macOS) and mobiles (iOS/Android). It provides architecture choices, security controls, operational runbooks, and cutover/rollback plans—without exposing any secrets.

**Principles**
- Identity‑centric access (prefer OpenVPN + Entra ID)
- Minimal routes (split‑tunnel by default)
- Private DNS for reliability
- Automate provisioning and auditing
- No secrets in source control