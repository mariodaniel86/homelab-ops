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


## Safe maintenance workflow

1. Establish live state with the narrowest read-only check.
2. Confirm service ownership, persistent-data locations, and backup status before proposing a change.
3. Explain the exact action, target, impact, risks, backup, and rollback.
4. Wait for explicit approval of that exact operation.
5. Verify service and application behavior after the approved action.
6. Update `references/inventory.md` and, when appropriate, `references/incident-log.md` or `references/decisions.md` with dated evidence.

A user choosing an option or asking for a recommendation is not approval to execute it.
