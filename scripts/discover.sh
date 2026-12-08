
#!/usr/bin/env bash
#
# homelab-ops: read-only Ubuntu and Docker discovery
# Version: 0.1.0
#
# Does not modify the host or Docker resources.
# Does not inspect container environment variables.

set -u
set -o pipefail

section() {
    printf '\n\n========== %s ==========\n' "$1"
}

run() {
    printf '\n$'
    printf ' %q' "$@"
    printf '\n'
    "$@" 2>&1 || printf '[Unavailable or command failed]\n'
}

# Default: use current user's Docker access.
# Optional: HOMELAB_DOCKER_SUDO=1 uses sudo for Docker commands.
if [[ "${HOMELAB_DOCKER_SUDO:-0}" == "1" ]]; then
    if ! command -v sudo >/dev/null 2>&1; then
        echo "ERROR: sudo is unavailable."
        exit 1
    fi
    DOCKER=(sudo docker)
else
    DOCKER=(docker)
fi

section "HOST IDENTITY"
run hostname
run uname -a

if [[ -r /etc/os-release ]]; then
    cat /etc/os-release
fi

section "CPU AND MEMORY"
run lscpu
run free -h

section "FILESYSTEM USAGE"
run df -hT

section "STORAGE DEVICES"
if command -v lsblk >/dev/null 2>&1; then
    run lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
fi

section "NETWORK INTERFACES"
if command -v ip >/dev/null 2>&1; then
    run ip -brief address
fi

section "SYSTEM UPTIME"
run uptime

section "DOCKER CLIENT AND SERVER"

if ! command -v docker >/dev/null 2>&1; then
    echo "Docker CLI is not installed or is not in PATH."
    exit 0
fi

run "${DOCKER[@]}" version
run "${DOCKER[@]}" compose version

run "${DOCKER[@]}" info --format \
    'Docker root: {{.DockerRootDir}}
Storage driver: {{.Driver}}
Server version: {{.ServerVersion}}
Operating system: {{.OperatingSystem}}
Architecture: {{.Architecture}}'

section "ALL CONTAINERS"

run "${DOCKER[@]}" ps -a \
    --no-trunc \
    --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'

section "CONTAINER HEALTH AND RESTART COUNTS"

"${DOCKER[@]}" ps -aq | while IFS= read -r container_id; do
    [[ -n "$container_id" ]] || continue

    "${DOCKER[@]}" inspect --format \
'Name: {{.Name}}
Image: {{.Config.Image}}
State: {{.State.Status}}
Health: {{if .State.Health}}{{.State.Health.Status}}{{else}}not configured{{end}}
Exit code: {{.State.ExitCode}}
Restart count: {{.RestartCount}}
Started: {{.State.StartedAt}}
Finished: {{.State.FinishedAt}}
Compose project: {{index .Config.Labels "com.docker.compose.project"}}
Compose service: {{index .Config.Labels "com.docker.compose.service"}}
Compose working directory: {{index .Config.Labels "com.docker.compose.project.working_dir"}}
Compose config files: {{index .Config.Labels "com.docker.compose.project.config_files"}}
Ports: {{json .NetworkSettings.Ports}}
Mounts: {{range .Mounts}}{{.Type}} {{.Source}} -> {{.Destination}} (RW={{.RW}}); {{end}}
---' "$container_id" 2>&1 || echo "Unable to inspect container: $container_id"
done

section "DOCKER IMAGES"

run "${DOCKER[@]}" images \
    --digests \
    --no-trunc

section "DOCKER NETWORKS"
run "${DOCKER[@]}" network ls

section "DOCKER VOLUMES"
run "${DOCKER[@]}" volume ls

section "DOCKER STORAGE USAGE"
run "${DOCKER[@]}" system df

section "SYSTEM SERVICES"

if command -v systemctl >/dev/null 2>&1; then
    run systemctl list-units \
        --type=service \
        --state=running \
        --no-pager
else
    echo "systemctl unavailable."
fi

section "DISCOVERY COMPLETE"

echo "Read-only discovery finished."
echo "No containers, images, volumes, networks, or host settings were changed."
