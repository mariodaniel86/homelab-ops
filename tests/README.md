# Local tests

These tests use local mocks and do not connect to or modify the homelab.

Run from the repository root:
- scripts/validate.sh — Bash syntax and static parameter-expansion checks.
- tests/test-remote-ops.sh — smoke tests for remote/ops.sh using a fake Docker CLI.

The tests are intentionally conservative. They do not prove compatibility with every Docker Engine version or validate live host behavior. Live checks must still use the documented approval-gated execution path.
