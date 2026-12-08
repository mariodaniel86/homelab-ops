
# homelab-ops

A safety-first Codex skill for discovering, troubleshooting, documenting,
and maintaining a self-hosted homelab.

## Goals

- Discover existing infrastructure without assumptions.
- Inspect Docker, Compose, containers, networks, volumes, and storage.
- Diagnose unhealthy and restarting services.
- Investigate image freshness and update risks.
- Document infrastructure and operational procedures.
- Require explicit approval before infrastructure changes.

## Supported environment

Initial target:

- Ubuntu Linux
- SSH access
- Docker Engine
- Docker Compose
- Mixed Docker, Compose, and Portainer management

## Safety model

The initial release is read-only.

No service restarts, image pulls, deployments, configuration edits,
permission changes, or destructive operations are performed without
explicit user approval.

Never commit credentials, private keys, environment files, or live
infrastructure reports.

## Project structure

- `SKILL.md` — Codex operating instructions
- `scripts/` — read-only discovery and audit tools
- `references/` — infrastructure operating guidance
- `templates/` — reusable reports
- `reports/` — local reports; excluded from Git

## Version

Current development target: `v0.1.0`

## Status

Under development. Infrastructure-specific assumptions must be verified
against the actual server before operational use.
