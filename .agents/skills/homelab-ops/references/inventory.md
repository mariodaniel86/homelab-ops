# Homelab inventory

> Living operational record. Unknown values stay unknown until verified. Historical observations are not automatically current state.

## Verification rules
- **Verified** means directly observed from a dated live check or user-confirmed current configuration.
- **Historical** means observed previously; re-check before relying on it.
- **Needs verification** means plausible or partially supported but not confirmed.
- Record the date, evidence source, and scope for important updates.
- Never store credentials, private keys, tokens, secret environment values, or raw sensitive command output here.

## Hosts
| Hostname | Role | OS / version | Access | Status | Last verified / evidence |
|---|---|---|---|---|---|
| honeyc | Primary homelab host (role inferred from prior operational notes) | Linux Mint 22.2 (Zara), Ubuntu Noble base — historical | SSH via existing user configuration; account previously observed as mario | Historical; verify live | Prior repository baseline; date not recorded |

## Hardware and storage
| Item | Known detail | Status | Notes |
|---|---|---|---|
| Memory | 16 GiB RAM | Historical | Re-check with live discovery |
| Data disk mount | /mnt/HDD_sdb1 | Historical | Verify mount and backing device before use |
| Root filesystem | Separate from data disk | Needs verification | Exact device/filesystem unknown |

## Container platform and services
| Component / service | Known detail | Status | Notes |
|---|---|---|---|
| Docker Engine | Previously installed and accessible | Historical | Verify current version and user access |
| Docker Compose | Previously installed | Historical | Verify current plugin/version |
| Portainer | Previously observed | Historical | Determine whether currently active and its management scope |
| Immich | Previously observed | Historical | Container/stack names, ports, volumes and Compose path unknown |
| Papra | Previously observed | Historical | Container/stack names, ports, volumes and Compose path unknown |
| Jellyfin (Docker) | Previously observed; config/cache ownership repaired to UID/GID 1000:1000 | Historical | A native systemd Jellyfin service was also observed; identify both independently |
| Jellyfin (systemd) | Previously running | Historical | Do not stop/disable without exact approval |
| Glance | Removed at user's request; image and host files intentionally retained | Historical | Re-check before cleanup; do not assume removal state changed |

## Network
| Item | Current value | Status |
|---|---|---|
| LAN address / DHCP reservation | UNKNOWN | Not recorded |
| VLANs / subnet layout | UNKNOWN | Not recorded |
| DNS resolver / local DNS | UNKNOWN | Not recorded |
| Gateway / firewall | UNKNOWN | Not recorded |
| Reverse proxy / ingress | UNKNOWN | Not recorded |
| VPN / remote access topology | UNKNOWN | Not recorded |
| Published service ports | UNKNOWN | Must be discovered from live state |

## Management and safety constraints
- Management is mixed; determine per-service ownership before any change.
- Compose labels are historical clues only. Expected Compose files were absent from expected project directories during a prior investigation.
- Do not change Docker socket permissions.
- Do not invoke sudo automatically.
- Do not run prune, volume deletion, or destructive storage commands as routine maintenance.
- All infrastructure modifications require exact, scoped user approval.

## Update log
| Date (UTC) | Change / observation | Evidence | Status |
|---|---|---|---|
| Not recorded | Initial inventory seeded from existing repository baseline and skill notes | Existing server-baseline.md and SKILL.md | Historical; verify live |
