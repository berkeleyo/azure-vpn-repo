# RUNBOOK – Azure Point‑to‑Site VPN Operations

## Purpose
Day‑2 operations: provisioning changes, certificate/token rotation, profile updates, and troubleshooting for macOS and mobile users.

---

## Standard changes (with approvals)
1. **Add/Update address pool**: Maintain non‑overlapping CIDR. Update split‑tunnel routes accordingly.
2. **Add/Remove routes**: Keep the set minimal; document business justification.
3. **DNS updates**: Prefer Private DNS in Azure; validate name resolution over the tunnel.
4. **Switch auth method**: Pilot first. If moving to OpenVPN + Entra ID, align Conditional Access policies.
5. **Rotate certificates/keys**: Stage new profile, notify users, and withdraw old trust anchors after cutover.

---

## Export and distribute client profiles
- **OpenVPN + Entra ID**: Export from VPN Gateway and distribute the `azurevpnconfig.xml` (macOS) or `.ovpn` (mobile OpenVPN) via MDM/EMM.
- **IKEv2**: Distribute a signed profile (`.mobileconfig` for macOS/iOS) with the client certificate, if applicable.

> Never email profiles or embed secrets in tickets. Use your secure software distribution channel.

---

## Troubleshooting quick wins
- **Cannot reach private name**: Check DNS path; ensure Private DNS or gateway‑pushed DNS is configured.
- **Tunnel connects but no access**: Verify split‑tunnel routes; check NSGs and host firewalls.
- **MFA/compliance prompts loop (OpenVPN + Entra ID)**: Inspect Conditional Access policy scope and device state.
- **macOS profile import fails**: Validate XML structure and certificate blobs; re‑export.
- **Mobile fails on IKEv2**: Confirm certificate EKUs and server identity; verify SHA‑256 fingerprints.

---

## Rollback
See `docs/ROLLBACK.md`. Keep a **pre‑change export** of the gateway config and profiles.

---

## Logging & Alerts
- Enable VPN diagnostics to Log Analytics.
- Create alerts for gateway CPU, tunnel failures, and auth errors.
- Periodically review sign‑in logs for Conditional Access failures.

---

## Change history
Record ticket IDs, dates, and approvers here.