# SECURITY

- **Authentication**: prefer **OpenVPN + Entra ID** with Conditional Access (MFA, compliant device).
- **Authorization**: scope access via minimal route prefixes and network policy (NSGs, firewalls).
- **Certificates**: if using IKEv2 or RADIUS with certs, implement issuance/rotation and revocation.
- **Secrets**: never store keys/tokens in Git. Use Key Vault/MDM for secure distribution.
- **DNS**: use Private DNS or gateway‑pushed DNS; avoid host file overrides.
- **Logging**: enable diagnostics to Log Analytics; alert on failures and anomalies.
- **Hardening**: restrict management endpoints; use least privilege for operators.