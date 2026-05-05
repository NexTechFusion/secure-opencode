# AI Coding Security Harness Landscape (Broad Research)

Date: 2026-05-05
Focus:
- Claude Code security hardening
- OpenCode-style harness patterns
- reusable ideas for agentic coding safety layers

## Goal

Separate the market into:
1. **Verified / public / concrete**
2. **Vendor-led / partially verified**
3. **Weak-evidence / hype-adjacent**

This is not a vanity list. It is a practical landscape for deciding what patterns to copy into `secure-opencode`.

---

## Executive summary

The strongest concrete market pattern is not a single product.
It is a **stack**:

1. **policy gates**
2. **runtime hooks/plugins**
3. **prompt-injection scanning on tool output**
4. **evidence / verify-before-done gates**
5. **audit trail / checkpoints**
6. **real containment (container / VM / restricted host)**

### Best concrete inspirations found
- **Anthropic Claude Code hooks + permissions + sandboxing docs**
- **lasso-security/claude-hooks**
- **etherman-os/HoldTheGoblin**
- **OpenCode’s own plugin + permission architecture**

### Best practical conclusion
If you want a serious harness, combine:
- **Lasso-style content hygiene**
- **HoldTheGoblin-style completion/evidence hygiene**
- **OpenCode policy + plugin enforcement**
- **container/VM boundary for true autonomy**

---

# 1. Verified / public / concrete

## A. Anthropic Claude Code native security model

### What is clearly verified
Anthropic’s docs explicitly support:
- hooks
- permissions
- sandboxed bash / sandboxing guidance

### Concrete pattern
- `PreToolUse` / `PostToolUse` style hooks
- permission controls
- sandbox boundary as a first-party concept

### Why this matters
This is the cleanest reference model for security-enhanced coding agents.
It validates the broader market thesis that real hardening is:
- not just prompts
- not just “be careful” rules
- but **execution-time controls**

### Relevance to OpenCode
OpenCode doesn’t mirror Claude Code exactly, but its plugin system is close enough to emulate the same defensive posture.

---

## B. Lasso Security — `claude-hooks`

Repo:
- `https://github.com/lasso-security/claude-hooks`

### Verified observations
- public GitHub repo exists
- positioned as security + utility hooks for Claude Code
- directly focused on **indirect prompt injection**
- installs a **PostToolUse**-style defender
- scans tool outputs such as:
  - files
  - web pages
  - bash output

### Most important pattern
**Scan tool output before the model trusts it.**

This is a major insight because many harnesses focus only on:
- path blocking
n- command blocking

But a coding agent can also be manipulated by malicious content it reads.
Lasso’s pattern treats content itself as hostile.

### Why this matters for `secure-opencode`
Current `secure-opencode` is stronger on tool restriction than on content hygiene.
The biggest missing capability is:
- prompt-injection scanning of README / HTML / fetched content / command output
- warning or quarantining suspicious content before the model consumes it fully

### Confidence
**High** — concrete repo, readable public docs/README, strong thematic fit.

---

## C. HoldTheGoblin

Repo:
- `https://github.com/etherman-os/HoldTheGoblin`

### Verified observations
- public GitHub repo exists
- positioned as a **local-first verification layer** for AI coding agents
- explicitly supports:
  - dangerous tool-call blocking where hooks exist
  - tests and security scans before completion
  - evidence reports
  - checkpoints / rollback
  - audit-like event writing

### Most important pattern
**Do not let the agent call work “done” without evidence.**

This is a stronger completion model than normal guardrails.
Instead of only stopping dangerous commands, it forces the system to ask:
- what tests ran?
- what scans passed?
- what proof exists?
- can we checkpoint / rollback?

### Why this matters for `secure-opencode`
This is the clearest next-step upgrade beyond current plugin blocking.
The biggest missing capability in `secure-opencode` is a true:
- verify-before-done gate
- evidence report
- checkpoint / audit flow

### Confidence
**High** — concrete repo, detailed README, direct harness design.

---

## D. OpenCode native permission + plugin architecture

### Verified observations
From docs/source review:
- permissions are broad by default unless overridden
- plugins can intercept tool calls before execution
- local/global plugin loading is a supply-chain surface
- permissions + plugin hooks form the main enforcement layer

### Most important pattern
OpenCode is flexible enough to host a meaningful harness, but it does **not** provide true safety by default.

### Why this matters
This confirms that `secure-opencode` is the right direction:
- tighten permissions
- add plugin enforcement
- reduce environment inheritance
- separate agent roles

### Confidence
**High** — based on direct docs/source review.

---

# 2. Vendor-led / partially verified

## E. Qoris AI — Knox + Harness

Site:
- `https://qoris.ai`

### Verified observations
Public site text explicitly references:
- **Knox Governance & Qoris Harness · Now Live**
- “Trust Layer for Enterprise AI”
- “Every agent action — governed, remembered, and auditable”
- governance, policies, security, memory, orchestration themes

### What is real enough to say
Qoris is clearly presenting a security/governance layer for enterprise AI agents, including a named harness and Knox security layer.

### What is not yet strongly verified from this pass
- exact technical mechanism
- public open-source code
- concrete hook implementation details
- how much is product copy vs deeply inspectable runtime control

### Best extracted idea
The strong pattern here is **governed + remembered + auditable agent actions**.
That aligns with:
- audit logs
- checkpoints
- policy decision records
- memory of prior decisions / state

### Confidence
**Medium** — vendor site is real and relevant, but implementation depth not yet independently verified.

---

## F. Trent AI

Site:
- `https://www.trent.ai`

### Verified observations
Public site text strongly positions Trent as an:
- **Agentic AI Security Platform**
- AI security posture management layer
- security advisor for agent/application design
- architecture risk surfacing layer

It also explicitly references Claude Code and OpenClaw in site text.

### What is real enough to say
Trent is clearly in the AI-agent security posture / design-security category.

### What is not yet strongly verified from this pass
- exact runtime enforcement hooks
- public code
- concrete harness artifacts
- direct equivalence to a plugin/hook-based coding harness

### Best extracted idea
Trent seems strongest as a **design-time / posture-time security layer**, less clearly as a low-level runtime harness from this pass.

### Confidence
**Medium** — vendor presence is clearly real, but low-level mechanism remains under-verified in this pass.

---

# 3. Weak-evidence / under-verified / hype-adjacent in this pass

## G. `cc-security-scan`

### Current status
This name was part of the earlier social-style summary, but this pass did **not** establish a strong, high-confidence public repo/product footing.

### What that means
It may exist in some form, but I do not currently have enough clean evidence to rank it beside Lasso or HoldTheGoblin.

### Confidence
**Low** for market significance from this pass.

---

## H. Broad “AgentShield” / generic shield-style claims

### Current status
The term shows up socially as a pattern/theme more than as one clearly dominant, verified public harness from this pass.

### What that means
Useful as a conceptual category, but not enough evidence yet for a strong product-level recommendation.

### Confidence
**Low to medium**, depending on which specific implementation is meant.

---

# 4. Pattern map — what each class contributes

## Lasso-style pattern
**Problem solved:** hostile content reaches the model

Best contribution:
- prompt-injection / content scanning
- detect malicious instructions in:
  - README
  - HTML
  - shell output
  - fetched docs

## HoldTheGoblin-style pattern
**Problem solved:** agent declares success without proof

Best contribution:
- verify-before-done
- tests/scans/evidence reports
- checkpoints / rollback
- audit events

## Qoris-style pattern
**Problem solved:** enterprise governance and memory of actions

Best contribution:
- policy memory
- action governance
- auditability
- enterprise control framing

## Trent-style pattern
**Problem solved:** insecure architecture/design posture

Best contribution:
- design-time security review
- posture management
- risk surfacing before runtime

## OpenCode native pattern
**Problem solved:** host platform needs enforceable extension points

Best contribution:
- permissions
- plugin intercepts
- local harness implementation surface

---

# 5. What `secure-opencode` already covers vs misses

## Already covers reasonably well
- ask-by-default execution posture
- direct sensitive-path blocking
- basic dangerous shell command blocking
- localhost/internal URL blocking, including bash-based bypass attempts
- build-agent restriction from web/MCP expansion
- minimal-environment launcher

## Main gaps after this broader pass

### Gap 1 — prompt-injection scanning
Need Lasso-style scanning of tool outputs, not just path/command policies.

### Gap 2 — verify-before-done
Need HoldTheGoblin-style:
- tests/scans gate
- evidence output
- “no success without proof”

### Gap 3 — structured audit trail
Need JSONL/structured policy events and verification events.

### Gap 4 — checkpoints / rollback
Need a lightweight checkpoint story before risky mutations.

### Gap 5 — broader secret taxonomy
Need more secret/credential file patterns beyond current set.

### Gap 6 — interpreter-based post-approval abuse
Need stricter controls for `python/node/perl/bash -lc` style exfil and indirect execution if a human grants broad bash.

---

# 6. Recommended roadmap for `secure-opencode`

## Phase 1 — content hygiene
Inspired mostly by Lasso:
- scan read/web/bash outputs for prompt-injection markers
- add warnings / blocklists / untrusted-content wrapping
- consider truncation/quarantine for suspicious outputs

## Phase 2 — evidence gate
Inspired mostly by HoldTheGoblin:
- add `verify` script/command
- run test/lint/security scans before completion
- emit a compact evidence report
- deny “done” without evidence

## Phase 3 — audit + memory
Inspired by HoldTheGoblin + Qoris:
- JSONL policy decision log
- verification results log
- checkpoint metadata

## Phase 4 — stricter execution mode
- optional strict-secret profile
- optional strict-interpreter profile
- container-first max-security wrapper

---

# 7. Final ranking

## Strongest verified harness patterns
1. **Anthropic native hooks/permissions/sandboxing model**
2. **Lasso `claude-hooks`**
3. **HoldTheGoblin**
4. **OpenCode plugin/permission architecture as the implementation substrate**

## Meaningful but less deeply verified in this pass
5. **Qoris / Knox / Harness**
6. **Trent AI**

## Under-verified from this pass
7. **cc-security-scan**
8. **generic shield/hype names without stronger public technical artifacts**

---

# 8. Bottom line

If the question is:

> “What should we actually copy into a strong OpenCode harness?”

Then the answer is:

### Copy from Lasso
- prompt-injection scanning on tool output
- treat external content as hostile

### Copy from HoldTheGoblin
- verify-before-done
- evidence reports
- checkpoints
- audit events

### Copy from Claude Code’s native model
- hooks + policy + sandbox mindset

### Use OpenCode as the substrate
- permissions
- plugins
- role-separated agents
- minimized environment

And then remember the final constraint:

> A strong harness on a sensitive host is still weaker than a strong harness inside a disposable container/VM.
