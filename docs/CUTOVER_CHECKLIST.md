# CUTOVER CHECKLIST

## Pre‑cutover
- ✅ Pilot success on macOS and at least one mobile platform
- ✅ DNS resolution validated for target services
- ✅ Conditional Access policies tested (if using OpenVPN + Entra ID)
- ✅ Profiles exported and staged in MDM/EMM
- ✅ Monitoring and alerts enabled

## Cutover steps
1. Announce maintenance window and pilot → production rollout plan.
2. Apply gateway changes (routes/DNS/auth) during change window.
3. Distribute profiles to production groups.
4. Validate connectivity, name resolution, and app access with user reps.
5. Monitor logs/alerts for anomalies.

## Post‑cutover
- Collect user feedback and address issues.
- Retire old profiles after grace period.
- Update documentation and diagrams.