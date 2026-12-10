# SSH Operations

## Connection target

Set \`HOMELAB_SSH_TARGET\` to an SSH host alias already configured by the user. The Linux hostname \`honeyc\` is not assumed to be the SSH alias.

\`\`\`bash
export HOMELAB_SSH_TARGET=<existing-ssh-alias>
ssh "$HOMELAB_SSH_TARGET" hostname
\`\`\`

Use the user's existing SSH config, agent, and normal authentication method. Never request private key contents or passwords in chat. Do not write credentials into scripts, shell history, reports, or Git.

## Script transport

Local wrappers in \`scripts/\` send the fixed read-only program in \`scripts/remote/ops.sh\` over SSH. Only a fixed workflow name and, for diagnosis, a validated container name are passed as arguments.

The wrappers use a 10-second connection timeout. They do not force key-only or BatchMode authentication.

## Docker privilege

The remote program first tries Docker as the SSH user, then tries \`sudo -n docker\` if needed. If neither works, it exits with an explanation. It never changes Docker socket ownership or permissions and never edits sudoers.

If sudo authentication is required, the user should establish it through their normal SSH session and then rerun the read-only workflow. Do not store a sudo password in the repository or pass it as a command argument.

## Host verification

Before any operation, verify the SSH target's hostname. Never silently switch to another host. If the target does not resolve to the expected homelab, stop and ask the user.
