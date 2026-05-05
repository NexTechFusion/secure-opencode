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
