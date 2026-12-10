# Incident Log

Historical verified incidents. Re-check live state before relying on these records.

## Docker Jellyfin startup failure — resolved

**Symptom:** Container logs showed \`System.UnauthorizedAccessException\` when Jellyfin attempted to create \`/config/log\`.

**Evidence:** The container ran as UID/GID \`1000:1000\`; the host config and cache directories were root-owned with mode \`755\`. The host account \`mario\` used matching UID/GID \`1000:1000\`.

**Approved repair performed by user:** Ownership was corrected for \`/home/mario/jellyfin/config\` and \`/home/mario/jellyfin/cache\`, then the Docker Jellyfin container was restarted.

**Verification:** Container reported \`running\`, \`healthy\`, restart count \`0\`, exit code \`0\`. User confirmed the web UI opened and media playback worked.

**Unchanged:** The separate native systemd Jellyfin service was not modified.

## Glance container retirement — completed

**Symptom:** Glance repeatedly restarted because \`/app/config/glance.yml\` was missing.

**User decision:** User confirmed Glance was no longer used and approved removal of its container.

**Action:** User ran \`docker rm -f glance\`.

**Verification:** User confirmed the container no longer appeared in \`docker ps -a\`.

**Intentionally retained:** Glance image and host files/config directory. No image, volume, network, or host directory cleanup was performed.
