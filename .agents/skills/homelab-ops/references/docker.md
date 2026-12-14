# Docker Operations

## Management ownership

Before changing a service, identify whether it is managed by:

- Docker Compose
- Portainer
- Direct Docker commands
- systemd or another host-level manager

Use Compose labels and Portainer metadata as evidence, but verify actual files and stack state. A Compose project label does not prove that the original Compose YAML still exists.

Do not use \`docker compose down\` unless the actual project files and ownership have been verified. Do not recreate a container from guessed configuration.

## Container investigation

Collect:

1. State, health, restart count, exit code, and timestamps.
2. Image reference and image ID.
3. Recent relevant logs, treated as sensitive.
4. Mounts and volume associations.
5. Published ports and network membership.
6. Compose labels and project paths.
7. Dependencies and host-level services.
8. Resource consumption when needed.

Never dump container environment variable values or full configuration objects.

## Health interpretation

- \`running\` with \`healthy\`: positive signal, not proof that the application works.
- \`running\` with \`unhealthy\`: inspect health-check output and logs.
- \`restarting\`: investigate exit code, logs, mounts, permissions, and dependencies.
- \`exited\`: inspect exit code and finish time.
- \`no healthcheck\`: health is unknown; do not label it unhealthy solely for lacking a health check.

Application-level verification (web UI, API, or playback) may be needed after a repair.

## Image inventory and updates

The current \`image-audit.sh\` reports locally available images, tags, IDs, digests, and container references. It does not query registries or determine whether an image is current.

For future registry-aware checks, identify the correct registry and repository, compare immutable digests where possible, account for multi-architecture manifests, and review upstream release notes. Do not treat \`latest\` or image creation timestamps as proof of freshness.

Never pull or deploy an image without approval.

## Storage

Inspect filesystem capacity, Docker image/container/volume usage, named volumes, and bind mounts.

Never run Docker prune commands or remove volumes as routine cleanup. Confirm ownership and backup status before any cleanup proposal.

## Change verification

After an approved change:

- Verify container state and health.
- Inspect relevant logs.
- Confirm application availability where possible.
- Confirm persistent data remains accessible.
- Check related host services were not unintentionally affected.
- Record exactly what changed and the result.
