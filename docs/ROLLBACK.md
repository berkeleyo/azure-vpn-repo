# ROLLBACK

## Conditions to trigger rollback
- Authentication failures affecting >X% of users
- DNS/name resolution regression
- Routing or NSG changes blocking critical services

## Rollback actions
1. Revert P2S configuration to the last known good export.
2. Restore previous route set and DNS servers.
3. Re‑distribute the prior client profile to affected groups.
4. Monitor until KPIs stabilize.