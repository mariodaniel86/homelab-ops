#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "\${BASH_SOURCE[0]}")/.." && pwd)"
mapfile -t candidates < <(find "$ROOT/scripts" -type f -name '*.sh' -print | sort)
for file in "\${candidates[@]}"; do
    bash -n "$file"
    printf 'OK  %s\n' "\${file#"$ROOT/"}"
done
printf 'Validated %d shell scripts. No SSH connection was made.\n' "\${#candidates[@]}"
