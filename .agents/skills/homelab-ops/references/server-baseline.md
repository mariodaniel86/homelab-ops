# Historical Server Baseline

This is a historical snapshot from prior discovery and troubleshooting. It is not current inventory. See inventory.md for confidence-labelled status, and re-check live state before making decisions. The original observation date was not retained.

## Host

- Hostname: `honeyc`
- OS: Linux Mint 22.2 (Zara), based on Ubuntu Noble.
- Kernel observed: `7.0.0-44-generic`.
- CPU: Intel Core i7-8750H, 6 cores / 12 threads.
- Memory: 16 GiB.
- Storage: root filesystem on `/dev/sda2`; separate data disk `/dev/sdb1` mounted at `/mnt/HDD_sdb1`.
- Access: SSH; user `mario` has sudo access.

Do not describe this machine as Ubuntu Server.

## Docker services observed

- Immich: server, PostgreSQL, machine learning, and Valkey containers; healthy at the time of discovery.
- Papra: running.
- Portainer: running.
- Jellyfin: Docker container repaired and verified healthy; web UI and media playback both worked.
- Glance: container removed at the user's request; image and host files retained.

## Jellyfin incident

The Docker Jellyfin container ran as UID/GID `1000:1000`, but its host config and cache directories were root-owned and mode `755`. The container could not create `/config/log`.

The user confirmed that host user `mario` had matching UID/GID `1000:1000` and applied ownership changes to only:

- `/home/mario/jellyfin/config`
- `/home/mario/jellyfin/cache`

After a Docker container restart, the container reported `running` and `healthy`, restart count `0`, and exit code `0`. The user then confirmed the web interface opened and media playback worked.

A native systemd Jellyfin service was also active during the investigation. It was not changed. Do not stop or disable it without separate explicit approval.

## Glance retirement

Glance repeatedly failed because `/app/config/glance.yml` was missing and had a high restart count. The user confirmed they no longer used it and authorized removal of the container. `docker rm -f glance` was run by the user; the container no longer appeared in `docker ps -a`. The image and `/home/mario/glance` files were intentionally retained.

## Management metadata caveat

Jellyfin and Glance had Compose project labels, but their labels pointed to Compose YAML files that were absent from the expected directories during the investigation. Neither showed a Portainer stack label. Do not assume the YAML files now exist or use `docker compose down` until ownership and files are verified.


## Current-state caution

This record preserves useful history, including resolved incidents and prior hardware observations. Do not copy its values into current operational assumptions without a fresh check. Record new observations, their source, and verification date in `inventory.md`; keep this file as historical context.
