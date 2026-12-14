# homelab-ops

A safety-first Codex skill for understanding and operating a real homelab. It provides reusable read-only workflows for discovery, container health, focused diagnostics, local image inventory, and storage audits.

The intended assistant personality is a friendly, technically sharp homelab buddy. The operating model is **guided**: inspect and explain independently within the available execution boundary; obtain explicit, scoped approval before infrastructure changes.

## Design principles
- Current live evidence beats historical notes.
- Unknown values remain unknown; never invent IPs, ports, VLANs, paths, or credentials.
- Keep current inventory, historical incidents, and architecture decisions separate.
- Identify service ownership before proposing changes.
- Prefer minimal, reversible changes and verify outcomes.
- Do not bypass sandbox restrictions or silently elevate privileges.

## Current target environment
The existing repository records honeyc as a prior homelab host, previously observed running Linux Mint 22.2 (Zara), Docker Engine, and Docker Compose. Other details in the skill and inventory are historical until re-verified.

See .agents/skills/homelab-ops/references/inventory.md for confidence-labelled details. Do not assume the recorded baseline is still current.

## Workflows
| Script | Purpose |
|---|---|
| scripts/discover.sh | Host and Docker baseline |
| scripts/health-check.sh | Container states, health, and restart counts |
| scripts/diagnose.sh CONTAINER | Focused container inspection and recent logs |
| scripts/image-audit.sh | Local image inventory and container image references |
| scripts/storage-audit.sh | Filesystem and Docker storage usage |
| scripts/validate.sh | Local Bash syntax and static validation; no SSH |

Set HOMELAB_SSH_TARGET to the existing SSH alias on the machine where the scripts run. The alias may differ from the host's Linux hostname. Use the user's existing SSH identity and agent; do not put credentials in this repository.

For a health check on honeyc, Codex should use the supported approval-gated host execution path when available. A matching hostname does not prove that commands execute on the real host. Never use SSH to bypass sandbox restrictions.

All current operational workflows are intended to be read-only. The image audit is a local inventory only; it does not compare registry versions or pull images.

## Validation
Run scripts/validate.sh for local Bash syntax and static checks. Run `bash tests/test-remote-ops.sh` to exercise the read-only remote operations script against a local mock Docker CLI. These tests do not connect to or modify the homelab.

## Safety
- No restarts, pulls, deployments, removals, permission changes, or configuration edits without explicit, narrowly scoped approval.
- No automatic sudo escalation or Docker socket permission changes.
- No prune or volume deletion commands as routine cleanup.
- Treat logs and remote output as sensitive; redact before sharing.
- Never commit raw discovery reports, credentials, private keys, .env files, or sensitive host details.
- After approved changes, verify the result and update the living inventory with evidence and verification date.

## Repository layout
- AGENTS.md — project-wide persona, collaboration, and safety instructions
- .agents/skills/homelab-ops/SKILL.md — operational workflow
- .agents/skills/homelab-ops/references/ — inventory, procedures, incidents, and decisions
- .agents/skills/homelab-ops/scripts/ — local wrappers and read-only host operations
- tests/ — local validation and mock-based tests

## Current limitations
- Registry-aware image freshness comparison is not implemented.
- Backup verification, network/DNS/reverse-proxy auditing, security auditing, monitoring, and alerting are not implemented.
- No dashboard or management platform is included.
