# Secure OpenCode Enhancement

This package is a concrete hardening layer for OpenCode on this machine.

## Why this exists

Your current global OpenCode config is too permissive for serious autonomous use:

- `permission.* = allow`
- `mcp_* = allow`
- `external_directory = allow`
- global plugin loading is enabled

That means OpenCode can, by default, read broadly, run shell commands broadly, touch paths outside the repo, and invoke MCP tools with very little friction.

## What this package gives you

- `opencode.secure.json` — a safer baseline config
- `plugins/security-guard.js` — runtime guardrails for tools, secrets, URLs, and interpreter abuse
- `plugins/prompt-injection-guard.js` — output-side prompt-injection detector for `read`, `webfetch`, and `bash`
- `agents/research.md` — research-only agent with no edits
- primary `build` agent policy is defined in `opencode.secure.json`
- `bin/install-secure-opencode.sh` — install helper (backs up current config)
- `bin/secure-opencode.sh` — launch helper using this secure profile
- `bin/verify-secure-opencode.sh` — evidence/verification gate that writes reports
- `audit/` — local JSONL + verification evidence artifacts
- `CURRENT-RISK-AUDIT.md` — short audit of the current setup

## Security model

This is defense in depth, not a single switch.

1. **Permissions** decide what OpenCode should ask/deny.
2. **Plugin guardrails** block obviously dangerous reads/commands/URLs.
3. **Prompt-injection guard** treats fetched/read content as potentially hostile.
4. **Agent profiles** separate research from build behavior.
5. **Minimal environment launch** reduces accidental secret bleed.
6. **Verify/evidence gate** creates proof instead of trusting agent completion.
7. **External containment** is still recommended for high autonomy.

## Recommended operating modes

### 1) Safe daily host mode
Use the secure config and plugin. Keep shell mostly ask-based.

### 2) Research mode
Use the `research` agent. No edits, no bash, web allowed with review.

### 3) High-autonomy build mode
Only in a disposable container / VM / worktree with:

- no production secrets
- restricted network if possible
- temporary credentials only
- throwaway branch / worktree

## Important limits

This package improves OpenCode a lot, but it does **not** replace sandboxing.
If you run OpenCode directly on the host with real secrets loaded, the host still matters more than any config file.

## Quick start

### Review only
```bash
cat /root/secure-opencode/CURRENT-RISK-AUDIT.md
cat /root/secure-opencode/opencode.secure.json
```

### Install with backup
```bash
bash /root/secure-opencode/bin/install-secure-opencode.sh
```

### Launch with secure profile
```bash
bash /root/secure-opencode/bin/secure-opencode.sh /path/to/project
```

The scripts install/copy the plugins into OpenCode's standard plugin directory so they auto-load.

### Run verification / evidence gate
```bash
bash /root/secure-opencode/bin/verify-secure-opencode.sh /root/secure-opencode
```

Outputs:
- `/root/secure-opencode/audit/policy-events.jsonl`
- `/root/secure-opencode/audit/verify-report.json`
- `/root/secure-opencode/audit/verify-report.md`

## What is stronger now

- extra secret-path coverage: `.npmrc`, `.netrc`, `.pypirc`, `.docker/config.json`, `gcloud`, more credential-shaped files
- prompt-injection detection on tool outputs
- interpreter/exfil heuristics for `python/node/perl/ruby/bash -c` style commands touching sensitive paths
- structured local audit evidence
- explicit verify report generation

## Recommended next step

Before applying this globally, diff it against your current setup and decide whether you want:

- conservative host mode
- container-first mode
- separate secure and fast profiles
- a stricter completion policy that refuses “done” until verify passes
