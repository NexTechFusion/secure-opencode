# HarnessV2 Status / Readiness Report

Date: 2026-05-05
Path: `/root/secure-opencode/harnessV2`

## Executive verdict

`harnessV2` is now a **credible security harness package**, not just a config sketch.

It includes:
- runtime guardrails
- prompt-injection scanning
- verify/evidence gate
- completion blessing gate
- explicit build/research/review launchers
- container-first max-security mode
- adversarial regression corpus with optional deep verification

## What is implemented

### Core guardrails
- `plugins/security-guard.js`
- `plugins/prompt-injection-guard.js`
- broader secret-path coverage
- localhost/internal URL blocking
- interpreter/exfil heuristics

### Governance and evidence
- `bin/verify-secure-opencode.sh`
- `bin/mark-done-secure-opencode.sh`
- `audit/policy-events.jsonl`
- `audit/verify-report.json`
- `audit/verify-report.md`
- `audit/completion-state.json`
- `audit/completion-blessing.json`
- `audit/completion-blessing.md`

### Roles
- `bin/run-build-secure.sh`
- `bin/run-research-secure.sh`
- `bin/run-review-secure.sh`
- `agents/research.md`
- `agents/review.md`

### Containment mode
- `opencode.container.strict.json`
- `container-profile/Dockerfile`
- `container-profile/README.md`
- `bin/run-containerized-secure-opencode.sh`

### Adversarial tests
- `tests/fixtures/malicious/`
- `tests/fixtures/benign/`
- optional `VERIFY_DEEP=1`

## Important validation outcomes

### Normal verify
- passed
- lightweight default path preserved

### Deep verify
- passed with 20 checks, 0 fails, 1 skip
- caught and forced a real fix for bare `.env` access in interpreter command strings

### Completion gate
- success path verified
- stale/changed-target denial path verified

### Role launchers
- smoke-tested with stub `opencode` binary to confirm effective role-specific primary-agent config rewriting

### Container mode
- Docker available on host
- dry-run launcher output validated

## What this is good for

Best fit:
- strict host-supervised OpenCode usage
- safer research/review/build separation
- higher-autonomy sessions inside container isolation
- disciplined “don’t call it done without proof” workflows

## What this is not

It is **not**:
- a kernel sandbox
- a complete exfiltration-proof system
- a substitute for VM/container/network controls on a sensitive host
- the same thing as a deepsec-style vulnerability research pipeline

## Remaining limits

- host-level approval can still expand blast radius
- regex/pattern-based protections are helpful but not mathematically complete
- deeper live integration tests against actual OpenCode behavior would still improve confidence
- deepsec-style app vulnerability discovery is still a separate future workflow

## Recommendation

For real use:
1. use host mode when supervising closely
2. use review/research modes for least privilege
3. use container-first mode for higher autonomy
4. run `verify`
5. run `mark-done`

## Bottom line

**Ready to use as a serious hardened OpenCode package.**

The next big improvements are likely:
- stronger live integration tests, and/or
- a separate deepsec-style security review workflow.
