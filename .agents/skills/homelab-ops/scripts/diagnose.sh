#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "\${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/ssh.sh
source "$SCRIPT_DIR/lib/ssh.sh"

if [[ $# -ne 1 ]]; then
    echo "Usage: HOMELAB_SSH_TARGET=<ssh-alias> $0 <container-name>" >&2
    exit 2
fi
homelab_run_remote diagnose "$1"
