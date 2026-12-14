# Diagnostics

## General sequence

1. Confirm the execution context and target. Use approval-gated host execution for honeyc when available; use the configured SSH target from another computer. A matching hostname alone does not prove host execution.
2. Run the read-only health operation through approval-gated host execution on honeyc, or run \`scripts/health-check.sh\` over SSH from another computer.
3. Run \`scripts/diagnose.sh <container>\` for the affected container.
4. Inspect relevant dependencies, mounts, network membership, and host services.
5. Separate verified evidence from hypotheses.
6. Propose the smallest corrective action and wait for approval.

## Common failure categories

- Permission denied: compare container process UID/GID with host bind-mount ownership and mode. Do not recursively change ownership until the exact mount and intended identity are verified.
- Missing configuration: inspect the configured mount source, destination, and expected file. Do not invent a replacement config.
- Restart loop: inspect logs, exit code, health check, dependencies, and timestamps before restarting or upgrading.
- Port conflict/unreachable service: inspect actual port bindings, network mode, listening host processes, and firewall rules. Do not change ports without approval.
- Storage pressure: distinguish filesystem usage from Docker's reported reclaimable space. Never assume an image or volume is unused.

## Log handling

The diagnostic script redacts lines containing common secret-like keywords. This is only a best-effort filter. Treat all log output as sensitive and review it before quoting or storing it.
