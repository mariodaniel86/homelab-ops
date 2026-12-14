#!/usr/bin/env bash
# Local-only smoke tests. Fake Docker CLI; never connects to or modifies the homelab.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OPS="$ROOT/.agents/skills/homelab-ops/scripts/remote/ops.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/docker" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
case "${1:-}" in
  info) exit 0 ;;
  ps)
    if [[ "${MOCK_DOCKER_FAIL_PS:-0}" == "1" ]]; then exit 23; fi
    if [[ "${2:-}" == "-aq" ]]; then printf 'mock-container-id\n'; else printf 'CONTAINER ID  NAMES\nmock-container-id  mock-service\n'; fi
    ;;
  inspect)
    if [[ "${2:-}" == "--format" ]]; then
      printf 'Name=/mock-service\nImage=example/mock:latest\nState=running\nHealth=not-configured\nRestartCount=0\n'
    else
      exit 0
    fi
    ;;
  logs) printf 'mock log line\n' ;;
  version|images|network|volume|system|compose) printf 'mock docker %s\n' "$*";;
  *) printf 'unexpected docker args: %s\n' "$*" >&2; exit 64 ;;
esac
MOCK
chmod +x "$TMP/docker"

PATH="$TMP:$PATH" bash "$OPS" health > "$TMP/health.out"
grep -q 'Name=/mock-service' "$TMP/health.out"

if MOCK_DOCKER_FAIL_PS=1 PATH="$TMP:$PATH" bash "$OPS" health > "$TMP/failure.out" 2>&1; then
    echo "Expected failed container listing to return non-zero." >&2
    exit 1
fi
grep -q 'Unable to list containers' "$TMP/failure.out"
PATH="$TMP:$PATH" bash "$OPS" diagnose mock-service > "$TMP/diagnose.out"
grep -q 'RECENT LOGS' "$TMP/diagnose.out"
grep -q 'mock log line' "$TMP/diagnose.out"
if PATH="$TMP:$PATH" bash "$OPS" invalid > "$TMP/invalid.out" 2>&1; then
    echo "Expected unsupported workflow to fail." >&2
    exit 1
fi
echo "PASS: remote operations health, diagnose, and invalid-mode smoke tests."
