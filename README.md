# homelab-ops

A safety-first Codex skill for operating a real homelab. It provides reusable read-only workflows for discovery, container health, diagnostics, local image inventory, and storage audits.

## Design

Codex selects and runs the workflow appropriate to the user's request. For a health check on honeyc, Codex uses the supported approval-gated host execution mechanism when available. From another computer, it uses the user's configured SSH identity and alias. A matching hostname does not prove that commands run on the host.

This is not a dashboard or an autonomous maintenance agent. All infrastructure changes require explicit, narrowly scoped user approval.

## Current target environment

- Host: \`honeyc\`
- OS: Linux Mint 22.2 (Zara), based on Ubuntu Noble
- Access: SSH using the user's existing SSH config/agent
- Host account: \`mario\` with sudo access
- Container platform: Docker Engine and Docker Compose
- Service management: mixed; identify ownership per service

Set the SSH alias configured on the user's machine before running a workflow over SSH:

\`\`\`bash
export HOMELAB_SSH_TARGET=<existing-ssh-alias>
\`\`\`

Do not assume the SSH alias is the same as the host's Linux hostname. Do not store credentials in this repository.

## Workflows

| Command | Purpose |
|---|---|
| \`scripts/discover.sh\` | Host and Docker baseline |
| \`scripts/health-check.sh\` | Container states, health, and restart counts |
| \`scripts/diagnose.sh <container>\` | Focused container inspection and redacted recent logs |
| \`scripts/image-audit.sh\` | Local image inventory and container image references |
| \`scripts/storage-audit.sh\` | Filesystem and Docker storage usage |
| \`scripts/validate.sh\` | Local Bash syntax validation; no SSH |

All workflows are read-only. The image audit does **not** yet compare deployed images against registry versions.

## Quick start

\`\`\`bash
export HOMELAB_SSH_TARGET=<existing-ssh-alias>
scripts/validate.sh
scripts/health-check.sh
\`\`\`

The read-only health operation runs Docker as the current user only. If access is unavailable, it stops and reports the issue. It does not invoke sudo or change Docker socket permissions. Do not use SSH to bypass the sandbox.

## Safety

- No restarts, pulls, deployments, removals, permission changes, or configuration edits.
- No environment variable values are inspected.
- Recent logs are filtered for common secret-like keywords, but must still be treated as sensitive.
- No Docker prune or volume deletion commands.
- No raw reports or server output should be committed.
- Ask for explicit approval before every infrastructure change and verify any approved operation.

## Repository layout

- \`SKILL.md\` — Codex instructions and approval policy
- \`scripts/\` — local wrappers, shared routing helper, and read-only host operations
- \`references/\` — operating procedures and verified baseline
- \`tests/\` — local validation checks

## Version

Proposed development target: \`v0.2.0\` (not released).

## Current limitations

- Registry-aware image freshness comparison is not implemented.
- Backup verification, network/DNS/reverse-proxy auditing, security auditing, monitoring, and alerting are not implemented.
- No dashboard or management platform is included.
