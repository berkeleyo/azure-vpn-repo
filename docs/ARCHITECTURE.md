# ARCHITECTURE

## Components
- **VNet** with dedicated **GatewaySubnet**
- **VPN Gateway** (zone‑redundant where available)
- **P2S configuration** using either:
  - **OpenVPN + Entra ID** (interactive sign‑in, Conditional Access)
  - **IKEv2** (certificate‑based or RADIUS)
- **Private DNS** (Azure) for internal name resolution
- **Log Analytics** workspace for diagnostics

## Routing
- **Split‑tunnel**: push only required prefixes (recommended)
- **Force‑tunnel**: optional, sends all traffic via Azure; requires egress/NAT design

## Diagrams
```mermaid
graph TD
  U[Client: macOS/iOS/Android]-- TLS/IKE --> G[Azure VPN Gateway]
  G-- Private routes --> V[VNet subnets]
  V-- Private DNS --> D[Resolver / Private DNS Zones]
  G-- Logs --> L[Log Analytics]
```