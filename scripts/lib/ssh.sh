#!/usr/bin/env bash
# Shared local SSH transport for homelab-ops wrappers.

HOMELAB_OPS_ROOT="$(cd -- "$(dirname -- "\${BASH_SOURCE[0]}")/../.." && pwd)"

homelab_error() {
    printf 'ERROR: %s\n' "$*" >&2
    return 1
}

homelab_run_remote() {
    local mode="\${1:-}"
    local container="\${2:-}"
    local target="\${HOMELAB_SSH_TARGET:-}"
    local remote_command

    [[ -n "$target" ]] || {
        homelab_error "Set HOMELAB_SSH_TARGET to an existing SSH config alias."
        return 2
    }
    command -v ssh >/dev/null 2>&1 || {
        homelab_error "ssh is not installed or not in PATH."
        return 2
    }

    case "$mode" in
        discover|health|diagnose|images|storage) ;;
        *) homelab_error "Unsupported workflow: $mode"; return 2 ;;
    esac

    if [[ "$mode" == "diagnose" ]]; then
        [[ "$container" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ ]] || {
            homelab_error "Provide a valid container name (letters, digits, dot, underscore, hyphen)."
            return 2
        }
    else
        container=""
    fi

    [[ -r "$HOMELAB_OPS_ROOT/scripts/remote/ops.sh" ]] || {
        homelab_error "Remote operations script is missing."
        return 2
    }

    # The only interpolated values are mode and a container name validated above.
    printf -v remote_command 'bash -s -- %q %q' "$mode" "$container"

    printf 'Connecting to SSH target: %s\n' "$target" >&2
    ssh -o ConnectTimeout=10 "$target" "$remote_command" \
        < "$HOMELAB_OPS_ROOT/scripts/remote/ops.sh"
}
