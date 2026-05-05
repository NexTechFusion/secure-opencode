# Security Harness Setup Blueprint

Date: 2026-05-05
Target: agentic coding setups (OpenCode / Claude Code style)

## Executive summary

A strong security harness is not one feature.
It is a **stack**.

The best setup pattern from current public evidence is:

1. **default-deny / ask-by-default permissions**
2. **pre-execution policy hooks**
3. **post-execution content scanning**
4. **out-of-band verification before completion**
5. **structured audit trail**
6. **role separation / RBAC**
7. **real containment** for high-autonomy runs

---

## Best public inspirations

### Anthropic Claude Code docs
Use for:
- hooks lifecycle model
- permission model
- sandbox/security model

### lasso-security/claude-hooks
Use for:
- prompt-injection scanning on tool output
- treating fetched/read/bash content as hostile

### HoldTheGoblin
Use for:
- verify-before-done
- checkpoints
- evidence reports
- completion gates

### Vercel deepsec
Use for:
- security investigation workflow
- scan → investigate → revalidate → enrich → export
- multi-agent review for false-positive reduction

### claude-notary
Use for:
- hook-level RBAC
- out-of-band verification
- signed evidence / trust enforcement mindset

### awesome-claude-hooks
Use for:
- profile-based install model
- bats/shellcheck-tested hook bundles
- category-driven hook packaging

### claude_code_management_scripts
Use for:
- operational hygiene
- stale permissions cleanup
- startup/context bloat monitoring
- long-lived installation maintenance

---

## The 7-layer setup model

## Layer 1 — Baseline permissions

Goal:
- stop the agent from starting with too much freedom

Recommended shape:
- `* = ask`
- deny direct access to obvious secret paths
- deny dangerous writes to config / git / env material
- deny high-risk network targets by default

Why:
- this is the backbone; everything else is weaker if baseline permissions are broad

---

## Layer 2 — Pre-execution guardrails

Goal:
- inspect intended actions before they happen

Recommended checks:
- dangerous shell commands
- localhost / metadata / internal network targets
- sensitive path access
- interpreter-style exfil attempts
- config/plugin self-mutation attempts

Why:
- permissions alone are often too coarse
- agents pivot tools; pre-exec hooks catch the actual command/path/URL

---

## Layer 3 — Post-execution content hygiene

Goal:
- do not blindly trust what tools return

Recommended checks:
- prompt-injection markers in:
  - README
  - HTML
  - fetched docs
  - shell output
- secret redaction in outputs
- suspicious instructions embedded in content

Why:
- content itself is an attack surface
- Lasso’s pattern is one of the clearest real improvements in the field

---

## Layer 4 — Verification / evidence gate

Goal:
- the agent must prove success, not merely claim it

Recommended shape:
- run a verification command before marking work done
- independently check:
  - syntax
  - lint
  - tests
  - security-specific checks
- write:
  - machine-readable report
  - human-readable report

Best pattern:
- HoldTheGoblin + claude-notary style
- out-of-band or independent rerun is stronger than trusting self-report

---

## Layer 5 — Audit trail

Goal:
- create evidence of decisions and events

Recommended artifacts:
- `policy-events.jsonl`
- verify reports
- decision logs for blocked actions
- optional stamps/checkpoints

Why:
- you want reviewability
- you want to know what was blocked, what was detected, and what passed

---

## Layer 6 — Role separation / RBAC

Goal:
- different agents should have different powers

Recommended roles:
- **build**: local code changes, no web/MCP by default
- **research**: read + web only, no edits
- **reviewer**: read-only + verify
- **deploy**: separate and highly constrained, ideally not available in normal sessions

Advanced pattern:
- hook-level RBAC like claude-notary
- reviewer physically cannot write
- planner physically cannot mutate

---

## Layer 7 — Real containment

Goal:
- reduce blast radius when approvals happen or patterns miss

Recommended modes:
- disposable container
- VM
- worktree with no production secrets
- restricted egress where possible
- ephemeral credentials only

Why:
- the host is still the real boundary
- no regex/policy harness fully replaces runtime isolation

---

## Recommended implementation sequence

## Phase A — Strict host profile
Start with:
- ask-by-default permissions
- pre-exec guard plugin
- post-exec prompt-injection scanning
- audit JSONL

This is the minimum serious harness.

## Phase B — Evidence gate
Add:
- verify script
- reports
- completion policy
- optional checkpoint flow

This turns “safe-ish” into “trust but verify.”

## Phase C — Role models
Add:
- build / research / reviewer split
- optional deploy profile
- per-role command boundaries

This turns one agent into a governed system.

## Phase D — Containment mode
Add:
- container-first launcher
- stripped env
- throwaway home/workdir
- opt-in higher autonomy mode

This is the real jump in safety.

---

## Practical setup recipe

## Mode 1 — Daily safe host mode
Use when:
- you are actively supervising
- repo is local and trusted enough
- secrets exist on host, so you want strong approval friction

Enable:
- ask-by-default
- secret path denies
- localhost/internal URL blocking
- prompt-injection output scanning
- verify script before claiming done

## Mode 2 — Research mode
Use when:
- the agent needs web access or document inspection

Enable:
- read/web allowed with review
- no edit
- no bash
- prompt-injection scanning mandatory

## Mode 3 — Autonomous build mode
Use when:
- you want the agent to move faster

Only in:
- disposable container/VM/worktree

Enable:
- reduced approval friction inside the container
- verify gate mandatory
- audit logs mandatory
- no long-lived host credentials

## Mode 4 — Security review mode
Use when:
- you want the agent to find vulnerabilities, not just edit code

Pattern to copy from deepsec:
- scan sensitive areas first
- investigate findings
- revalidate with another pass
- export findings into fix tickets

---

## What to test in the harness itself

A good harness must test both:

### Static checks
- config parses
- scripts parse
- paths are wired correctly

### Behavioral checks
- direct secret read is blocked
- localhost/internal fetch is blocked
- dangerous shell is blocked
- secrets in output are redacted
- malicious prompt-injection text is detected
- benign content still passes

### Later adversarial checks
- archive indirection
- base64-wrapped content
- softer injection phrasing
- interpreter variations
- false-positive regression set

---

## Best design patterns to copy directly

### From deepsec
- scan → investigate → revalidate pipeline
- second-pass validation to reduce false positives

### From Lasso
- scan tool outputs, not only tool inputs

### From HoldTheGoblin
- no “done” without evidence
- checkpoint / verify flow

### From claude-notary
- trust enforcement at infrastructure layer
- RBAC + OOB verification mindset

### From awesome-claude-hooks
- installable profiles
- tested hook bundles
- simple onboarding UX

### From management-scripts setups
- clean stale permissions
- monitor context/token bloat
- treat long-lived installs as something that needs maintenance

---

## My recommendation for your setup

For your OpenCode-style harness, the strongest next version should look like this:

1. **strict host profile**
2. **prompt-injection guard**
3. **verify/evidence gate**
4. **audit log**
5. **role separation**
6. **optional container-first max-security launcher**
7. **later: deepsec-style security review mode** for finding app vulnerabilities, separate from runtime safety

That means:
- keep `harnessV2` as the runtime-safety harness
- later add a separate **security-review workflow** inspired by deepsec
- don’t mix “agent restraint” and “vulnerability research” into one blurry tool

---

## Bottom line

The best way to set up a security harness is:

> control actions before execution, distrust content after execution, require proof before completion, log everything meaningful, and run risky autonomy inside containment.

That is the common shape behind the strongest current public examples.