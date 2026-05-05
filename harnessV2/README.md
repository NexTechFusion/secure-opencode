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
- `agents/review.md` — review-only agent for diff inspection and verification
- primary `build` agent policy is defined in `opencode.secure.json`
- `bin/install-secure-opencode.sh` — install helper (backs up current config)
- `bin/secure-opencode.sh` — launch helper using this secure profile
- `bin/run-build-secure.sh` — explicit build-mode launcher
- `bin/run-research-secure.sh` — explicit research-mode launcher (read/web, no edits/bash)
- `bin/run-review-secure.sh` — explicit review-mode launcher (read-only + controlled verify commands)
- `bin/run-containerized-secure-opencode.sh` — container-first max-security launcher
- `bin/verify-secure-opencode.sh` — evidence/verification gate that writes reports
- `bin/mark-done-secure-opencode.sh` — completion gate that blesses done only if verify evidence is fresh and unchanged
- `audit/` — local JSONL + verification/completion evidence artifacts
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
cat /root/secure-opencode/harnessV2/CURRENT-RISK-AUDIT.md
cat /root/secure-opencode/harnessV2/opencode.secure.json
```

### Install with backup
```bash
bash /root/secure-opencode/harnessV2/bin/install-secure-opencode.sh
```

### Launch with secure profile
```bash
bash /root/secure-opencode/harnessV2/bin/secure-opencode.sh /path/to/project
```

### Launch explicit secure roles
```bash
bash /root/secure-opencode/harnessV2/bin/run-build-secure.sh /path/to/project
bash /root/secure-opencode/harnessV2/bin/run-research-secure.sh /path/to/project
bash /root/secure-opencode/harnessV2/bin/run-review-secure.sh /path/to/project
```

### Launch container-first max-security mode
```bash
bash /root/secure-opencode/harnessV2/bin/run-containerized-secure-opencode.sh /path/to/project
```

Optional:
- `DRY_RUN=1` to preview the Docker command
- `SECURE_OPENCODE_ALLOW_NET=1` to allow normal container networking instead of `--network none`
- `SECURE_OPENCODE_CONTAINER_IMAGE=...` to override the image name

Role behavior:
- **build**: local coding posture, web/MCP denied by default
- **research**: read + web only, no edits, no bash
- **review**: read-only inspection plus controlled `git diff` / `git show` / test / lint commands

The scripts install/copy the plugins into OpenCode's standard plugin directory so they auto-load.

### Run verification / evidence gate
```bash
bash /root/secure-opencode/harnessV2/bin/verify-secure-opencode.sh /root/secure-opencode/harnessV2
```

### Run deeper adversarial verification
```bash
VERIFY_DEEP=1 bash /root/secure-opencode/harnessV2/bin/verify-secure-opencode.sh /root/secure-opencode/harnessV2
```

Outputs:
- `/root/secure-opencode/harnessV2/audit/policy-events.jsonl`
- `/root/secure-opencode/harnessV2/audit/verify-report.json`
- `/root/secure-opencode/harnessV2/audit/verify-report.md`
- `/root/secure-opencode/harnessV2/audit/completion-state.json`

### Mark completion only after verify
```bash
bash /root/secure-opencode/harnessV2/bin/mark-done-secure-opencode.sh /root/secure-opencode/harnessV2
```

Behavior:
- refuses success if latest verify did not pass
- refuses success if the target changed after verify
- refuses success if verify evidence is stale (`MAX_VERIFY_AGE_SECONDS`, default `3600`)

Deep verify adds:
- malicious and benign prompt-injection fixture regression checks
- internal URL / interpreter secret-read security fixture checks
- explicit reporting of whether deep mode ran

Outputs:
- `/root/secure-opencode/harnessV2/audit/completion-blessing.json`
- `/root/secure-opencode/harnessV2/audit/completion-blessing.md`

## What is stronger now

- extra secret-path coverage: `.npmrc`, `.netrc`, `.pypirc`, `.docker/config.json`, `gcloud`, more credential-shaped files
- prompt-injection detection on tool outputs
- interpreter/exfil heuristics for `python/node/perl/ruby/bash -c` style commands touching sensitive paths
- structured local audit evidence
- explicit verify report generation
- completion blessing only when verify evidence is fresh and target contents are unchanged
- explicit build / research / review launchers with role-specific primary-agent posture
- container-first max-security launcher using a stricter contained config and explicit mounts
- deeper adversarial regression corpus with opt-in `VERIFY_DEEP=1` verification mode

## Recommended next step

Before applying this globally, diff it against your current setup and decide whether you want:

- conservative host mode
- container-first mode
- separate secure and fast profiles
- a stricter completion policy that refuses “done” until verify passes
- whether you want no-network-by-default contained sessions or a network-enabled contained profile
