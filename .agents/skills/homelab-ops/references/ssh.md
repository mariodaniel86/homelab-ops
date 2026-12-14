# SSH Operations

## Connection target

For SSH workflows, set \`HOMELAB_SSH_TARGET\` to an SSH host alias already configured by the user. Use the identity and agent configured for that alias; do not assume the Linux hostname \`honeyc\` is also the SSH alias.

\`\`\`bash
export HOMELAB_SSH_TARGET=<existing-ssh-alias>
ssh "$HOMELAB_SSH_TARGET" hostname
\`\`\`

Use the user's existing SSH config, agent, and normal authentication method. Never request private key contents or passwords in chat. Do not write credentials into scripts, shell history, reports, or Git.

## Script transport

When running from another computer, local wrappers in \`scripts/\` send the fixed read-only program in \`scripts/remote/ops.sh\` over SSH. For a health check on honeyc, use the supported approval-gated host execution mechanism to run that program outside the sandbox. Never use a matching hostname as proof of host execution or SSH to get around sandbox restrictions.

The wrappers use a 10-second connection timeout. They do not force key-only or BatchMode authentication.

## Docker privilege

The health program uses Docker as the current user only. If access is denied, it exits with an explanation; it does not invoke sudo or change Docker socket ownership or permissions.

If Docker access requires additional permissions, stop and explain the blocker. Do not store a sudo password in the repository or pass one as a command argument.

## Host verification

Before any operation, verify the SSH target's hostname. Never silently switch to another host. If the target does not resolve to the expected homelab, stop and ask the user.
