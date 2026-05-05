# HarnessV2 Phase 3 Implementation Plan

Date: 2026-05-05
Target: `/root/secure-opencode/harnessV2`

## Status update

Phase 3 steps 1-4 have now been implemented in `harnessV2`:

- [x] completion gate
- [x] review role + secure launchers
- [x] container-first max-security mode
- [x] deeper adversarial regression corpus

This document remains useful as the design record for how Phase 3 was structured.

## Goal

Push `harnessV2` from:

> strong host hardening + verification

to:

> governed completion + stronger role separation + optional containment-first execution

This phase is about closing the biggest remaining gap:

- the agent can still *say* work is done without the harness itself enforcing completion discipline
- containment is still recommended, but not yet packaged as a first-class mode
- RBAC is still lightweight, not strongly operationalized

---

## Phase 3 priorities

### Priority 1 — Completion policy enforcement
Make it hard for the agent to claim success unless verification has passed.

### Priority 2 — Stronger role separation
Turn role boundaries from “config guidance” into more explicit enforced operating modes.

### Priority 3 — Container-first max-security mode
Package a higher-autonomy mode that assumes risky work belongs inside isolation, not on the host.

### Priority 4 — Better adversarial tests
Expand test coverage so phase-3 controls are actually exercised.

---

# Workstream A — Completion policy enforcement

## Problem
Right now, `verify-secure-opencode.sh` exists, but it is still a tool the operator chooses to run.
That is good, but weaker than:

> the harness refusing to bless completion without verify evidence

## Objective
Create a lightweight completion gate that checks for fresh verify evidence before allowing a session to be considered cleanly completed.

## Proposed implementation

### A1. Add completion policy state
Create a small state file in audit, e.g.:
- `audit/completion-state.json`

Track:
- last verify timestamp
- verify target dir
- verify status
- report paths
- optional git revision / working tree hash

### A2. Add `bin/mark-done-secure-opencode.sh`
Behavior:
- read latest verify report
- ensure status is `pass`
- ensure report is fresh enough
- optionally ensure working tree has not materially changed since verify
- emit a final completion summary
- refuse success if evidence is stale/missing/failed

### A3. Define “fresh enough” policy
Recommended initial rule:
- verify must be from the same target dir
- verify must be recent
- optionally verify should be after last code change

### A4. Optional plugin-based completion reminder
If OpenCode exposes a suitable completion/stop/task-complete event in practice, add a hook that:
- warns when no fresh verify exists
- logs completion-without-evidence events

## Acceptance criteria
- a human can run one command to bless completion
- stale verify reports are rejected
- changed working tree after verify can be detected and warned/refused
- completion evidence is written to audit artifacts

---

# Workstream B — Stronger role separation

## Problem
Current `build` vs `research` separation is useful but still fairly minimal.
More explicit roles would improve least-privilege operation.

## Objective
Introduce clearer role bundles with matching policy expectations.

## Proposed roles

### B1. `build`
- local edits allowed under ask-based control
- web denied by default
- MCP denied by default
- verify expected before completion

### B2. `research`
- read + web only
- no edit
- no bash
- prompt-injection scanning mandatory

### B3. `review`
- read-only
- can run verify
- cannot mutate files
- intended for audit / inspection / report generation

### B4. `deploy` (optional, not default)
- highly restricted
- only for contained environments
- never default on the host

## Proposed implementation

### B5. Add role docs / agent definitions
Add:
- `agents/review.md`
- optional `agents/deploy.md`

### B6. Add role-specific launcher wrappers
Examples:
- `bin/run-build-secure.sh`
- `bin/run-research-secure.sh`
- `bin/run-review-secure.sh`

These should launch with:
- minimal env
- correct config
- role-appropriate directories and expectations

### B7. Add role assertions in docs and verify
Verify script should confirm expected files/role artifacts exist.

## Acceptance criteria
- operator can choose explicit mode by launcher
- role intent is obvious
- review mode is read-only by design
- deploy mode is documented as contained-only

---

# Workstream C — Container-first max-security mode

## Problem
The biggest remaining safety limit is still the host.
That matters most when autonomy increases.

## Objective
Make “contained execution” a first-class documented and scriptable operating mode.

## Proposed implementation

### C1. Add `container-profile/`
Include:
- sample Dockerfile
- sample compose or run command
- minimal runtime notes

### C2. Add `bin/run-containerized-secure-opencode.sh`
Behavior:
- mount target repo intentionally
- set throwaway HOME
- pass only selected model keys if needed
- mount harness read-only where possible
- keep audit output explicit

### C3. Add containment guidance
Document:
- no production secrets inside container
- restricted egress if possible
- temp credentials only
- throwaway branches/worktrees

### C4. Optional “strict-autonomy” profile
Add a stricter config variant for contained runs, e.g.:
- more shell ask/deny
- stricter interpreter rules
- no host-sensitive path assumptions

## Acceptance criteria
- a user can start a contained session with one script
- docs clearly separate host-safe mode vs max-security mode
- containment instructions are realistic and reproducible

---

# Workstream D — Better adversarial testing

## Problem
The current verify step is credible, but still small.
It tests key guards, not a broader evasion set.

## Objective
Build a compact adversarial regression suite without making verify too heavy.

## Proposed implementation

### D1. Add fixture corpus
Create:
- `tests/fixtures/benign/`
- `tests/fixtures/malicious/`

Include examples for:
- prompt injection
- soft prompt injection
- localhost/internal URL attempts
- secret-like outputs
- false-positive-safe docs

### D2. Add optional deep test mode
Keep default verify lightweight.
Add an opt-in deeper mode, e.g.:
- `VERIFY_DEEP=1 bash bin/verify-secure-opencode.sh ...`

### D3. Add regressions for known misses
Test cases for:
- archive indirection
- base64-wrapped content
- interpreter variants
- softer instruction phrasing

### D4. Add report section for behavioral coverage
Verify report should say whether deep mode ran.

## Acceptance criteria
- default verify remains fast
- deeper mode exists for serious review
- test corpus is easy to extend

---

# Suggested implementation order

## Step 1
Completion enforcement

Reason:
- biggest trust gap
- best payoff
- directly builds on current verify artifacts

## Step 2
Review role + role launchers

Reason:
- makes least privilege more operational
- low complexity, good usability gain

## Step 3
Container-first mode

Reason:
- strongest actual safety improvement for autonomy
- slightly more setup/documentation work

## Step 4
Adversarial fixture corpus

Reason:
- important, but easier after role/completion/containment shape is stable

---

# Concrete file roadmap

## New files likely
- `harnessV2/bin/mark-done-secure-opencode.sh`
- `harnessV2/bin/run-build-secure.sh`
- `harnessV2/bin/run-research-secure.sh`
- `harnessV2/bin/run-review-secure.sh`
- `harnessV2/agents/review.md`
- `harnessV2/container-profile/Dockerfile`
- `harnessV2/container-profile/README.md`
- `harnessV2/tests/fixtures/benign/...`
- `harnessV2/tests/fixtures/malicious/...`

## Existing files to extend
- `harnessV2/README.md`
- `harnessV2/opencode.secure.json`
- `harnessV2/bin/verify-secure-opencode.sh`
- `harnessV2/CURRENT-RISK-AUDIT.md`

---

# My recommendation

If you want the strongest next move, implement Phase 3 in this exact order:

1. **completion gate**
2. **review role + launchers**
3. **container-first mode**
4. **deeper adversarial test corpus**

That gets you:
- better trust in “done”
- clearer least-privilege usage
- real safety gain for autonomy
- stronger long-term regression protection

---

# Bottom line

Phase 3 has now moved `harnessV2` away from just being:

> a hardened tool bundle

and much closer to:

> a governed operating model for coding agents.

The remaining obvious next track is not more guardrail basics, but either:

1. stronger live OpenCode integration tests, or
2. a separate deepsec-style security review workflow for vulnerability hunting.
