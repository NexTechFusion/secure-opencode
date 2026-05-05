# Container-First Max-Security Mode

This profile is for higher-autonomy sessions where the host should **not** be the primary safety boundary.

## Goals
- disposable runtime
- throwaway HOME inside the container
- explicit repo mount
- explicit audit mount
- stricter contained config

## What this mode is for
Use this when you want the agent to move faster, but still keep a strong blast-radius boundary.

## What this mode is NOT
It is not a guarantee of safety. It is a practical containment layer that is much stronger than running the same autonomy directly on the host.

## Safety guidance
- do **not** mount unrelated host directories
- do **not** pass production secrets by default
- prefer temporary/limited credentials only
- use throwaway branches or worktrees
- restrict network egress further if your environment supports it

## Files used
- `../opencode.container.strict.json`
- `../plugins/security-guard.js`
- `../plugins/prompt-injection-guard.js`
- `../agents/research.md`
- `../agents/review.md`

## Build image
```bash
docker build -t secure-opencode-harnessv2 -f /root/secure-opencode/harnessV2/container-profile/Dockerfile /root/secure-opencode/harnessV2
```

## Run with launcher
```bash
bash /root/secure-opencode/harnessV2/bin/run-containerized-secure-opencode.sh /path/to/project
```

## Defaults
- mounts target repo at `/workspace`
- mounts audit dir at `/audit`
- mounts harness package read-only at `/harness`
- uses `/tmp/opencode-home` inside container
- uses strict contained config by default

## Optional env
- `SECURE_OPENCODE_CONTAINER_IMAGE` — default `secure-opencode-harnessv2`
- `SECURE_OPENCODE_ALLOW_NET=1` — allow normal networking instead of `none`
- `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `GEMINI_API_KEY` — only pass what you intentionally need

## Suggested workflow
1. create or use a throwaway worktree
2. run contained launcher
3. let agent work inside container
4. run verify
5. run mark-done
6. destroy the container session
