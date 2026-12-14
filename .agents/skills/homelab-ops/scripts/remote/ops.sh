#!/usr/bin/env bash
# Read-only host operations. Invoked locally or by scripts/lib/ssh.sh over SSH.
set -u
set -o pipefail

MODE="${1:-}"
CONTAINER="${2:-}"
FAILED=0

section() { printf '\n\n========== %s ==========\n' "$1"; }

# Continue gathering evidence, but make any failed check visible in final status.
run() {
    printf '\n$'
    printf ' %q' "$@"
    printf '\n'
    local status=0
    "$@" 2>&1 || status=$?
    if (( status != 0 )); then
        printf '[Command failed with exit status %s]\n' "$status"
        FAILED=1
    fi
    return 0
}

if ! command -v docker >/dev/null 2>&1; then
    echo "ERROR: Docker CLI is not installed or not in PATH on this host."
    exit 2
fi
if ! docker info >/dev/null 2>&1; then
    echo "ERROR: Docker access is unavailable to the current user."
    echo "No sudo escalation or permission changes were attempted."
    exit 2
fi
DOCKER=(docker)

container_exists() {
    "${DOCKER[@]}" inspect "$CONTAINER" >/dev/null 2>&1
}

container_inventory() {
    local id status ids
    if ! ids="$("${DOCKER[@]}" ps -aq --no-trunc)"; then
        echo "ERROR: Unable to list containers."
        FAILED=1
        return
    fi
    if [[ -z "$ids" ]]; then
        echo "No containers found."
        return
    fi
    while IFS= read -r id; do
        [[ -n "$id" ]] || continue
        status=0
        "${DOCKER[@]}" inspect --format 'Name={{.Name}}
Image={{.Config.Image}}
State={{.State.Status}}
Health={{if .State.Health}}{{.State.Health.Status}}{{else}}not-configured{{end}}
ExitCode={{.State.ExitCode}}
RestartCount={{.RestartCount}}
StartedAt={{.State.StartedAt}}
FinishedAt={{.State.FinishedAt}}
ComposeProject={{index .Config.Labels "com.docker.compose.project"}}
ComposeService={{index .Config.Labels "com.docker.compose.service"}}
ComposeWorkingDir={{index .Config.Labels "com.docker.compose.project.working_dir"}}
ComposeFiles={{index .Config.Labels "com.docker.compose.project.config_files"}}
Ports={{json .NetworkSettings.Ports}}
Mounts={{range .Mounts}}{{.Type}}:{{.Source}}->{{.Destination}}(RW={{.RW}});{{end}}
---' "$id" 2>&1 || status=$?
        if (( status != 0 )); then
            printf 'Unable to inspect container ID %s (exit %s).\n' "$id" "$status"
            FAILED=1
        fi
    done <<< "$ids"
}

case "$MODE" in
    discover)
        section "HOST IDENTITY"
        run hostname
        run uname -a
        if [[ -r /etc/os-release ]]; then cat /etc/os-release; fi
        section "CPU AND MEMORY"
        if command -v lscpu >/dev/null 2>&1; then run lscpu; else echo "lscpu unavailable."; fi
        if command -v free >/dev/null 2>&1; then run free -h; else echo "free unavailable."; fi
        section "FILESYSTEMS AND BLOCK DEVICES"
        run df -hT
        if command -v lsblk >/dev/null 2>&1; then run lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS; fi
        section "UPTIME"
        run uptime
        section "DOCKER ENGINE AND COMPOSE"
        run "${DOCKER[@]}" version
        run "${DOCKER[@]}" compose version
        run "${DOCKER[@]}" info --format 'DockerRoot={{.DockerRootDir}} StorageDriver={{.Driver}} ServerVersion={{.ServerVersion}} OperatingSystem={{.OperatingSystem}} Architecture={{.Architecture}}'
        section "CONTAINERS"
        run "${DOCKER[@]}" ps -a --no-trunc --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
        section "CONTAINER DETAILS"
        container_inventory
        section "IMAGES"
        run "${DOCKER[@]}" images --digests --no-trunc
        section "NETWORKS AND VOLUMES"
        run "${DOCKER[@]}" network ls
        run "${DOCKER[@]}" volume ls
        section "DOCKER STORAGE"
        run "${DOCKER[@]}" system df
        section "RUNNING SYSTEM SERVICES"
        if command -v systemctl >/dev/null 2>&1; then run systemctl list-units --type=service --state=running --no-pager; else echo "systemctl unavailable."; fi
        ;;

    health)
        section "CONTAINER HEALTH AND RESTART COUNTS"
        container_inventory
        ;;

    diagnose)
        if ! container_exists; then
            echo "ERROR: Container '$CONTAINER' was not found or cannot be inspected."
            exit 3
        fi
        section "CONTAINER STATE AND CONFIGURATION SUMMARY"
        run "${DOCKER[@]}" inspect --format 'Name={{.Name}}
Image={{.Config.Image}}
ImageID={{.Image}}
State={{.State.Status}}
Health={{if .State.Health}}{{.State.Health.Status}}{{else}}not-configured{{end}}
ExitCode={{.State.ExitCode}}
Error={{.State.Error}}
RestartCount={{.RestartCount}}
StartedAt={{.State.StartedAt}}
FinishedAt={{.State.FinishedAt}}
User={{.Config.User}}
NetworkMode={{.HostConfig.NetworkMode}}
Ports={{json .HostConfig.PortBindings}}
Mounts={{range .Mounts}}{{.Type}}:{{.Source}}->{{.Destination}}(RW={{.RW}});{{end}}
Networks={{range $name, $network := .NetworkSettings.Networks}}{{$name}}={{$network.IPAddress}};{{end}}
ComposeProject={{index .Config.Labels "com.docker.compose.project"}}
ComposeWorkingDir={{index .Config.Labels "com.docker.compose.project.working_dir"}}
ComposeFiles={{index .Config.Labels "com.docker.compose.project.config_files"}}' "$CONTAINER"
        section "RECENT LOGS (LAST 80 LINES; COMMON SECRET-LIKE LINES REDACTED)"
        status=0
        "${DOCKER[@]}" logs --timestamps --tail 80 "$CONTAINER" 2>&1 |
            sed -E '/(password|passwd|token|secret|api[_-]?key|authorization|bearer)/I s/.*/[REDACTED: log line matched sensitive keyword]/' || status=$?
        if (( status != 0 )); then FAILED=1; fi
        ;;

    images)
        section "LOCAL IMAGE INVENTORY (NO REGISTRY CHECK OR PULL)"
        run "${DOCKER[@]}" images --digests --no-trunc
        section "IMAGES REFERENCED BY CONTAINERS"
        run "${DOCKER[@]}" ps -a --no-trunc --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
        echo "This is a local inventory only. It does not establish whether registry updates are available."
        ;;

    storage)
        section "FILESYSTEM CAPACITY"
        run df -hT
        section "BLOCK DEVICES AND MOUNTS"
        if command -v lsblk >/dev/null 2>&1; then run lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS; fi
        section "DOCKER STORAGE SUMMARY"
        run "${DOCKER[@]}" system df
        section "DOCKER STORAGE DETAIL"
        run "${DOCKER[@]}" system df -v
        section "VOLUME INVENTORY (NO VOLUME CONTENTS READ)"
        run "${DOCKER[@]}" volume ls
        ;;

    *)
        echo "ERROR: Unsupported remote workflow."
        exit 2
        ;;
esac

section "READ-ONLY WORKFLOW COMPLETE"
if (( FAILED != 0 )); then
    echo "Completed with one or more failed checks. Review the output above."
    exit 1
fi
echo "All requested checks completed. No containers, images, volumes, networks, or host settings were changed."
