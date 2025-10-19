# Azure VPN – Real-World Implementation 📦🔐

![Redaction Badge](https://img.shields.io/badge/Redaction-Secrets%20Removed%20%E2%9C%85-0a7cff?style=for-the-badge)
> **Redaction statement:** This repository is scrubbed of secrets, tenant IDs, IP addresses, fully qualified domain names, and organization identifiers. Any placeholders like `<REDACTED>`, `<TENANT_NAME>`, and `<RESOURCE_GROUP>` are intentional. Do **not** commit real secrets or internal identifiers.

---

## ✨ Project
Document a practical, end‑to‑end **Azure Point‑to‑Site (P2S) VPN** rollout that enables secure client access from laptops and mobiles, backed by enterprise controls (identity, device compliance, certificates), and clean operational runbooks.

**Example pattern (for illustration only):**
> “Microsoft Form → SharePoint → Power Automate → Entra ID group → Conditional Access → time-bound Azure access outside the country.”

---

## 📚 What’s inside
- `README.md` — this file: overview, lifecycle, and diagrams
- `RUNBOOK.md` — step‑by‑step operations and troubleshooting
- `docs/` — focused, printable reference (Overview, Architecture, Security, Cutover, Rollback)
- `scripts/` — realistic, redacted scripts for provisioning and client profile generation

---

## 🧭 Scope & goals
- Explain how **Azure VPN (P2S)** works and the key building blocks
- Show **how to configure** it for **macOS** and **mobile (iOS/Android)** clients, without exposing secrets
- Provide **production‑grade** guidance: secure defaults, change management, cutover/rollback

---

## 🧠 How Azure VPN (P2S) works — succinctly
**P2S** gives individual devices a secure, encrypted tunnel into an Azure virtual network. Key pieces:

1. **Virtual Network (VNet)** — private address space for workloads.
2. **VPN Gateway** — managed gateway in a dedicated subnet (`GatewaySubnet`) that terminates client tunnels.
3. **Authentication** — typically **Entra ID (Azure AD)** with the **OpenVPN** protocol, or **cert‑based**/**RADIUS**. Device posture can be enforced with Conditional Access when using OpenVPN + Entra ID.
4. **Tunneling & routes** — routes push to clients via the VPN profile; split‑tunnel (only private ranges) or force‑tunnel (all Internet via Azure) is selectable.
5. **Name resolution** — clients must resolve private names. Either push DNS in the profile (where supported), use **Private DNS** in Azure, or ensure on‑prem/forwarders are reachable over the tunnel.
6. **Client profile** — XML/OVPN package the client imports (certs/issuer, gateway name, routes, DNS, auth method).

> **Note on DNS & split tunneling:** Editing local VPN config files may not affect DNS if the client ignores user overrides. Prefer gateway‑pushed DNS or Private DNS in Azure for reliability.

---

## 💻 macOS configuration (production-ready paths)
There are two proven approaches:

### Option A — Azure VPN Client (OpenVPN + Entra ID)
- Install **Azure VPN Client for macOS** from the App Store.
- Export a client profile from the VPN Gateway (**OpenVPN + Entra ID**) and **import** (`azurevpnconfig.xml`).
- Benefits: modern auth, Conditional Access (MFA, device compliance), certificate‑less user flow.
- Ideal when you need **identity‑centric** controls and smooth sign‑in.

### Option B — Native IKEv2 client (cert‑based or RADIUS)
- Create a P2S configuration on the gateway with **IKEv2**.
- Distribute a **user certificate** (or RADIUS creds) to macOS.
- Import the `.mobileconfig` (or configure via MDM). Good for locked‑down, certificate‑only deployments.

> **Tip:** Prefer **OpenVPN + Entra ID** for zero shared secrets and strong CA/Conditional Access integration. Use IKEv2 for simple cert‑based estates or when OpenVPN isn’t allowed.

---

## 📱 Mobile configuration (iOS & Android)
- **iOS**: Use the **native IKEv2** client (Settings → VPN) with **cert‑based** or RADIUS auth, or use an **OpenVPN** client app with an **OpenVPN profile** exported from the gateway. Manage at scale via MDM/EMM (profile payloads).
- **Android**: Use **OpenVPN** app with the exported profile, or native IKEv2 depending on your policy/device management stack.

> **Identity & MFA on mobile:** With OpenVPN + Entra ID, users sign in interactively and satisfy Conditional Access (e.g., MFA, compliant device). With IKEv2 + certs, posture enforcement shifts to certificate issuance and device management.

---

## 🔁 Delivery lifecycle
```mermaid
flowchart LR
    A[Discover 🔎] --> B[Design 🧩]
    B --> C[Build 🛠️]
    C --> D[Test ✅]
    D --> E[Cutover 🚀]
    E --> F[Operate 👩‍💻]
    F --> G[Optimize 📈]
```

### Key activities by stage
- **Discover**: confirm requirements, identity strategy (Entra ID vs certs), routing domains, DNS, compliance.
- **Design**: choose protocol(s), split vs force‑tunnel, address pools, HA zones, profile distribution, logging.
- **Build**: deploy VNet, Gateway, P2S config, Conditional Access, Private DNS, logging to Log Analytics.
- **Test**: macOS + iOS/Android clients; name resolution; route reachability; posture/MFA; failover.
- **Cutover**: staged rollout, pilot groups, monitoring, rollback plan.
- **Operate**: rotate certs/keys, profile updates, alerting, troubleshooting runbook.
- **Optimize**: telemetry, route minimization, zero‑trust hardening, automation.

---

## 🔌 Connection flow (Mermaid sequence)
```mermaid
sequenceDiagram
    autonumber
    participant U as User device (macOS/iOS/Android)
    participant C as VPN Client
    participant G as Azure VPN Gateway
    participant ID as Entra ID (Auth)
    participant V as Azure VNet

    U->>C: Select connection & connect
    C->>G: TLS handshake (OpenVPN) / IKE_SA_INIT (IKEv2)
    G->>ID: Redirect for user sign-in (OpenVPN + Entra ID)
    ID-->>G: Token issued (after CA checks: MFA/compliance)
    G-->>C: Tunnel established + routes/DNS
    C-->>V: Encrypted traffic to private subnets
    U-->>V: Access services (RDP/SSH/HTTPS/etc.)
```

---

## ✅ Secure-by-default checklist
- Enforce **OpenVPN + Entra ID** where possible (MFA, CA, device compliance)
- Use **split tunneling** unless policy mandates force‑tunnel
- Push **minimal routes**; avoid full VNet if not needed
- Use **Private DNS** in Azure; avoid brittle host-file hacks
- Collect **diagnostics** to Log Analytics and alert on failures
- Create **break‑glass** profile with strict controls and audit trail
- Automate provisioning with infra‑as‑code or scripts

---

## 🧩 Repository map
```
.
├── README.md
├── RUNBOOK.md
├── .gitignore
├── docs
│   ├── OVERVIEW.md
│   ├── ARCHITECTURE.md
│   ├── CUTOVER_CHECKLIST.md
│   ├── ROLLBACK.md
│   └── SECURITY.md
└── scripts
    ├── az-create-p2s.sh
    ├── az-generate-client-profile.sh
    ├── ps-create-p2s.ps1
    ├── openvpn
    │   └── azure-vpn-profile.ovpn
    └── sample-profile
        └── azurevpnconfig.xml
```

---

## 🚀 Getting started
1. Review `docs/ARCHITECTURE.md` and `docs/SECURITY.md`.
2. Customize placeholders in `scripts/*.sh` / `*.ps1`.
3. Provision with `scripts/az-create-p2s.sh` **or** `scripts/ps-create-p2s.ps1`.
4. Export a client profile with `scripts/az-generate-client-profile.sh`.
5. Distribute profiles via MDM/EMM or secure share.

> **Remember:** Replace all placeholders before use and never commit secrets.

---

## 📝 License
MIT (or choose your org’s standard).