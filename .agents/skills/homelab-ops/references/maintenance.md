# Maintenance

## Current capability

The scripts provide read-only discovery, container health inspection, focused container diagnostics, local image inventory, and storage reporting.

## Not implemented yet

- Registry-aware image freshness comparison.
- Backup verification and restore testing.
- Reverse proxy, DNS, and firewall audits.
- Security posture auditing.
- Monitoring, alerting, and proactive scheduled checks.
- Application deployment or update automation.

Do not claim these features are available until they are implemented and tested.

## Approval contract

Before any maintenance action, state the exact proposed command, target service/resources, expected impact, risk, and rollback. Wait for explicit approval of that exact action. A general request to "fix it" is not sufficient.

Never bundle unrelated changes into one approval request.
