# HarnessV2 Roundtable Check — Test Setup

Date: 2026-05-05
Scope:
- `harnessV2/bin/verify-secure-opencode.sh`
- `harnessV2/plugins/security-guard.js`
- `harnessV2/plugins/prompt-injection-guard.js`
- generated audit/report behavior

## Executive verdict

The **test setup is now materially better than before**.

It is no longer just a syntax/config sanity check.
It now includes **behavioral simulation tests** for the two most important runtime guards.

### Final judgment
- **Credibility of test setup:** good
- **Static coverage:** good
- **Behavioral coverage:** decent, improved materially
- **Adversarial depth:** still moderate, not exhaustive
- **Release confidence:** approve

---

## What changed during this check

A real flaw was found and fixed during the review:

1. **V2 plugin default audit paths still pointed at the old package root**
   - fixed to default to `/root/secure-opencode/harnessV2/audit`

2. **Secret scan initially false-positive'd on the test fixture itself**
   - the verify script contained a literal token-shaped string used for redaction testing
   - changed the fixture to runtime concatenation so the behavioral test remains valid without poisoning the secret scan

3. **Verify script was upgraded from static-only to mixed static + behavioral**
   - added simulation of `tool.execute.before` and `tool.execute.after`
   - added positive and negative prompt-injection cases

---

## Live verification result

Command run:

```bash
bash /root/secure-opencode/harnessV2/bin/verify-secure-opencode.sh /root/secure-opencode/harnessV2
```

Result after fixes:
- **Status:** pass
- **Pass:** 9
- **Fail:** 0
- **Skip:** 1
- **Policy events logged:** 8

Skip reason:
- `repo dirty check` skipped because `harnessV2` is a folder, not its own git repo

---

## Roundtable of experts

## 1) Security Test Engineer

### Verdict
**Approve.**

### Why
The setup now checks:
- JS syntax
- shell syntax
- config posture
- secret-pattern scan
- actual security-guard blocking behavior
- actual prompt-injection guard behavior

That is a meaningful step up from a paper-only harness.

### Remaining weakness
It still does not test a large matrix of evasions.

### Recommendation
Add more adversarial cases over time:
- more interpreter variants
- archive/encoded content cases
- more prompt-injection phrasings
- edge cases around benign false positives

---

## 2) Red Team Reviewer

### Verdict
**Better, but not fully adversarial yet.**

### Positive findings
- localhost curl blocking is now actually exercised
- sensitive path blocking is actually exercised
- secret redaction is actually exercised
- malicious content detection is actually exercised
- a benign content pass case exists, which is important

### Remaining gaps
The tests still do not deeply probe:
- base64-wrapped or chunked exfil patterns
- python/node variants without obvious sensitive path strings
- content that is borderline malicious but phrased softly
- false positives on security documentation / README examples

### Recommendation
Build a small adversarial corpus later instead of relying only on handcrafted single examples.

---

## 3) AppSec Reviewer

### Verdict
**Good baseline verification layer.**

### Positive findings
The verify script now confirms not just that files exist, but that:
- guard logic loads
- hooks execute
- core denials still hold
- audit artifacts are produced

### Concern
The secret scan is still regex-based and therefore necessarily crude.
It is useful as a cheap tripwire, but not a full secret scanner.

### Recommendation
If this grows further, optionally add:
- `gitleaks`
- `trufflehog`
- a dedicated policy test corpus

---

## 4) Platform Engineer

### Verdict
**Operationally sound.**

### Positive findings
- V2 path rewiring is now correct
- audit defaults now align with the V2 package root
- verify script writes both machine and human outputs
- results are readable and release-friendly

### Concern
Because `harnessV2` is not a standalone repo, one test is skipped.
That is fine, but should be understood rather than mistaken for weakness.

### Recommendation
If desired, make `harnessV2` its own git branch/repo/profile later.

---

## 5) DX / Maintainer Reviewer

### Verdict
**Approve with a note of caution.**

### Positive findings
The test setup is still lightweight enough to run quickly, which matters.
Heavyweight security verification that nobody runs is worse than a lean gate people actually use.

### Concern
As more checks get added, noise and false positives can creep in.
The initial secret-scan false positive during this review is a good reminder.

### Recommendation
Keep the verify script:
- fast
- deterministic
- focused on high-signal checks

Add deeper tests as optional layers, not by turning the main verify step into a monster.

---

## Bottom line

**Consensus:** the `harnessV2` test setup is now credible.

It moved from:

> “does the package look valid?”

to:

> “do the key guards actually fire under simulated hostile conditions?”

That is the right direction.

## Best next testing upgrades

1. add a small adversarial fixture corpus
2. add more false-positive regression cases
3. optionally add a deeper secret scanner as an opt-in check
4. optionally add a live OpenCode smoke test stage when the runtime is available

## Final recommendation

**Approve the V2 test setup as a strong lightweight gate.**

It is not exhaustive, but it is now real.