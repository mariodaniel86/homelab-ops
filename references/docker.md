
# Docker Operations

## Management ownership

Before changing any service, identify how it is managed.

Possible management methods:

- Docker Compose
- Portainer
- Direct Docker commands
- Other orchestration or management systems

Use Compose labels and available Portainer information as evidence.

Do not assume that a container without Compose labels is safe to recreate.

## Container investigation

For an unhealthy or restarting container, collect:

1. Container state and health.
2. Restart count and exit code.
3. Start and finish timestamps.
4. Recent relevant logs.
5. Image name, tag, ID, and digest.
6. Mounts and volume associations.
7. Published ports and network membership.
8. Resource consumption.
9. Dependencies and related services.

Avoid dumping environment variables or full configuration objects.

## Image updates

For each image:

- Identify the deployed tag and digest.
- Identify the registry.
- Check whether the image has a newer available version.
- Check upstream release notes.
- Look for breaking changes.
- Assess persistent data and configuration compatibility.

Do not assume that `latest` is the correct update target.

Do not pull or deploy an image without approval.

## Compose management

Before proposing a Compose change:

- Identify the actual project directory.
- Identify the actual Compose files.
- Identify the project name.
- Check whether Portainer manages the stack.
- Preserve existing configuration and environment references.

Never create a replacement Compose project simply because
the original project location is unknown.

## Docker storage

Inspect:

- Image storage usage.
- Container writable-layer usage.
- Named volumes.
- Bind mounts.
- Disk and filesystem capacity.

Never run Docker prune commands or remove volumes as routine cleanup.

## Change verification

After an approved change:

- Verify container state.
- Verify health checks.
- Inspect relevant logs.
- Confirm application availability where possible.
- Confirm persistent data remains accessible.
- Record what changed and the result.
