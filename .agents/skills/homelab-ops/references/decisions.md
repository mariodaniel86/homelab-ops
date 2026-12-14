# Architecture and operations decisions

Record durable choices and their rationale here. This is not an incident log or a list of temporary observations.

## Decision record format
For each decision, record:
- Date (UTC)
- Status: proposed, accepted, superseded, or retired
- Context / problem
- Decision
- Why this option was chosen
- Trade-offs and consequences
- Review trigger (what would make us revisit it)

## Existing decisions and constraints

### DEC-001 — Guided infrastructure changes
- Date: 2026-12-14
- Status: accepted
- Context: The user wants Codex to investigate and collaborate, but not independently modify the homelab.
- Decision: Read-only investigation may proceed within the available execution boundary. Every infrastructure modification requires explicit approval for that exact action.
- Why: Protect service availability, data, and user control while still allowing useful diagnosis.
- Trade-offs: More approval steps; fewer surprise changes.
- Review trigger: The user explicitly changes the autonomy preference.

### DEC-002 — Preserve existing SSH configuration and identity
- Date: Not recorded
- Status: accepted (existing repository constraint)
- Context: Credentials and SSH identity are managed outside this repository.
- Decision: Use the user's existing SSH config, agent, and configured host alias. Never store credentials or private keys in the repository.
- Why: Keep secrets out of Git and avoid inventing connection details.
- Trade-offs: Workflows depend on the user's local SSH setup.
- Review trigger: The user changes their access method.

### DEC-003 — Do not weaken Docker socket permissions
- Date: Not recorded
- Status: accepted (existing repository constraint)
- Context: Docker access may fail for the current user.
- Decision: Do not chmod the Docker socket or silently elevate privileges; report access limitations.
- Why: Docker access is effectively host-root access and should not be casually broadened.
- Trade-offs: Some diagnostics may be unavailable until the user deliberately configures access.
- Review trigger: The user explicitly requests a security review of Docker access.
