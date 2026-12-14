#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mapfile -t candidates < <(find "$ROOT/scripts" -type f -name '*.sh' -print | sort)
for file in "${candidates[@]}"; do
    bash -n "$file"
    printf 'OK  %s\n' "${file#"$ROOT/"}"
done
if grep -R -n -E '\\\$\{(BASH_SOURCE|DOCKER|2:-)' "$ROOT/scripts"; then
    echo "ERROR: Found escaped shell parameter expansions in scripts." >&2
    exit 1
fi
printf 'Validated %d shell scripts and parameter-expansion checks. No SSH connection was made.\n' "${#candidates[@]}"
