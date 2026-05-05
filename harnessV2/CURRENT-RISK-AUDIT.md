# Current OpenCode Risk Audit

Audited inputs:

- `/root/.opencode.json`
- `/root/.config/opencode/opencode.json`

## Current effective risk signals

### 1. Wildcard allow
Your current config includes:

```json
"permission": {
  "external_directory": "allow",
  "mcp_*": "allow",
  "*": "allow"
}
```

Impact:
- shell and edit operations are not meaningfully gated by default
- MCP tools can execute too freely
- OpenCode can touch paths outside the project without approval

### 2. Plugin auto-loading is active
Your config loads:

```json
"plugin": ["file:///root/.config/opencode/plugins/superpowers.js"]
```

Impact:
- plugin code executes with trust
- plugins are part of the attack surface
- project/plugin supply chain needs review discipline

### 3. Skills paths are broad
One config version includes `/root` in skill search paths.

Impact:
- expands the surface for accidental skill discovery/loading
- makes provenance less obvious

## Main consequence

The current setup is fine for convenience, but not for a hardened autonomous coding profile.

## Security objective of this package

Move from:

> default allow + convenience plugin setup

To:

> ask-by-default + explicit safe allowlist + runtime security plugin + role-separated agents

## What the upgraded harness now adds

Compared with the first pass, the package now also includes:

- **prompt-injection output scanning** for `read`, `webfetch`, and `bash` results
- **broader secret/path coverage** for `.npmrc`, `.netrc`, `.pypirc`, `.docker/config.json`, `gcloud`, and credential-shaped files
- **interpreter abuse heuristics** for `python/node/perl/ruby/bash -c` patterns touching sensitive paths
- **structured audit logging** to `audit/policy-events.jsonl`
- **verification/evidence reports** via `bin/verify-secure-opencode.sh`

## Still true: biggest remaining hard limit

Even with these upgrades, a host-level harness is still weaker than:

- disposable container execution
- VM isolation
- network egress controls
- ephemeral credentials

This package is a strong hardening layer, not magic containment.

## Container-first upgrade path

`harnessV2` now also includes a container-first max-security mode with:

- `opencode.container.strict.json`
- `container-profile/Dockerfile`
- `bin/run-containerized-secure-opencode.sh`

This does not eliminate all risk, but it materially improves the boundary for higher-autonomy sessions compared with running directly on the host.
