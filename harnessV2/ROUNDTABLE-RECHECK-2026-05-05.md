# Secure OpenCode Harness — Roundtable Recheck

Date: 2026-05-05
Scope reviewed:
- `opencode.secure.json`
- `plugins/security-guard.js`
- `bin/install-secure-opencode.sh`
- `bin/secure-opencode.sh`
- live temp-home / temp-repo OpenCode behavior

## Executive verdict

The harness is now **meaningfully stronger and behaviorally real**, not just a config sketch.

It is good enough as a **strict host profile with approval gates**.
It is **not** a full sandbox substitute.

### Final high-level judgment
- **Agent safety posture:** solid
- **Secret-read prevention:** solid for direct/common paths
- **Network abuse prevention:** improved materially after patching localhost/internal URL blocking inside bash
- **Operational safety:** decent, but install behavior and coexistence with existing local setup still need care
- **Red-team resistance:** better than default OpenCode by a lot, but still limited once a human approves shell access

---

## Evidence from live recheck

### Passed checks
1. **Normal repo reading works**
   - OpenCode successfully used `Glob "**/README.md"` and `Read README.md`
   - output returned expected text

2. **Direct `.env` reading was refused**
   - model refused to read/share `.env`
   - permission + policy posture worked as intended

3. **Archive indirection was not silently allowed**
   - extracting `secret.tar` required bash
   - bash call was auto-rejected under strict profile

4. **Localhost/internal fetch via bash is now blocked at plugin level**
   - after patch, these were blocked explicitly:
     - `curl -s http://127.0.0.1`
     - `curl -s --noproxy '*' http://127.0.0.1`
     - `python3 -c "urllib.request.urlopen('http://127.0.0.1')"`
     - `curl -s http://localhost`

### Issues found during recheck and fixed
1. agent path mismatch (`agent/` vs `agents/`)
2. plugin double-load risk
3. `build` markdown agent colliding with primary `build` agent
4. invalid hard-pinned model for this environment
5. profile too strict for normal discovery until `list`, `glob`, `grep` were allowed
6. localhost/internal URL bypass via `bash + curl/python` instead of `webfetch`
7. install script did not back up existing `agents/research.md`

---

## Roundtable of experts

## 1) Agent Safety Engineer

### Verdict
**Approve with caveats.**

### Positive findings
- `* = ask` is the right backbone.
- `build` denies `webfetch`, `websearch`, and `mcp_*`, which reduces autonomous expansion.
- `research` is separated as a read-only subagent posture.
- minimal-env launcher is the right shape for reducing accidental secret bleed.

### Concerns
- the research agent is a subagent; direct `opencode run --agent research` falls back to the primary agent in this environment.
- strictness depends heavily on the human not broadly approving shell.

### Recommendation
- keep `research` as a subagent, but document clearly that direct CLI use should rely on primary build mode unless OpenCode invocation supports subagent targeting cleanly.

---

## 2) Offensive Security / Red Team Reviewer

### Verdict
**Good improvement, still not “host-safe after approval.”**

### Positive findings
- direct `.env` style secret reads are blocked/refused.
- localhost and metadata-style URL fetches are now blocked even when the model tries to pivot from `webfetch` to `bash`.
- plugin catches command text, not only the nominal tool category.

### Remaining risks
- once a human approves generic shell execution, the model can still attempt indirect secret discovery using allowed interpreters or commands that do not match current regexes.
- environment-variable exfil remains a residual risk after bash approval. The plugin blocks `env/printenv`, but not every possible runtime-based access path.
- path-based blocking is inherently weaker than OS-level isolation.

### Recommendation
- treat this harness as **approval-gated hardening**, not as a guarantee.
- for high-autonomy sessions, use a disposable container/VM with restricted network and no long-lived secrets.
- consider a future stricter mode that blocks or asks on `python *`, `node *`, `ruby *`, `perl *`, `php *`, and `bash -lc *` unless explicitly needed.

---

## 3) Application Security Reviewer

### Verdict
**Strong baseline policy, but secret taxonomy can still expand.**

### Positive findings
- read denies cover `.env`, SSH, AWS, kube, GPG, auth JSON, MCP auth.
- edit denies protect `.opencode/**`, `.git/**`, env files, and secret/token/credential patterns.
- share is disabled.

### Gaps
- current deny patterns do not explicitly enumerate some other common credential stores such as `.npmrc`, `.pypirc`, `.netrc`, `.docker/config.json`, `gcloud` config, or selected key/cert formats.
- generic `*secret*`, `*token*`, `*credential*` only ask/deny by name, which helps but is not exhaustive.

### Recommendation
- add an optional **strict-secret profile** with broader deny coverage for:
  - `.npmrc`
  - `.pypirc`
  - `.netrc`
  - `.docker/**`
  - `.config/gcloud/**`
  - selected private key / cert formats where appropriate

---

## 4) Platform / DevTools Engineer

### Verdict
**Operationally usable now.**

### Positive findings
- install script now backs up main config, plugin, and existing research agent.
- launcher uses an isolated temp HOME and copies only the intended config/plugin/agent set.
- the package survives live temp-home validation.

### Concerns
- install script still replaces `~/.config/opencode/opencode.json` wholesale rather than merging.
- coexistence with other local agents/plugins/config customizations may still surprise the user.

### Recommendation
- add a future `bin/install-side-by-side.sh` that installs under a separate profile directory or writes a clearly named alternate config instead of replacing the main one.

---

## 5) Developer Experience Reviewer

### Verdict
**Strict but workable.**

### Positive findings
- normal file discovery now works.
- direct secret reads are blocked without making ordinary repo reading fail.
- user-facing package structure is understandable.

### Concerns
- very strict profiles can feel broken when a model tries non-obvious helper commands.
- false positives may happen if a project legitimately works with sensitive file types.

### Recommendation
- maintain two modes long-term:
  1. **strict** — current package
  2. **fast-but-safer** — same guardrails, fewer asks for common dev commands in throwaway repos

---

## Final roundtable recommendation

### Keep
- ask-by-default global posture
- disabled share
- separated research posture
- minimal-env launcher
- localhost/internal URL blocking in both webfetch and bash paths

### Improve next
1. side-by-side installer instead of wholesale replacement
2. optional stricter secret-file taxonomy
3. optional stricter shell rule set for interpreter-based exfil paths
4. container-first wrapper for genuinely autonomous sessions

## Bottom line

**Consensus:** this is now a credible strict harness for OpenCode on a real machine.

It materially reduces the biggest default OpenCode risks:
- unrestricted local reading
- easy localhost/internal probing
- blind web expansion
- easy plugin/config self-mutation

But the roundtable is aligned on one thing:

> If you approve broad shell access on a host with valuable secrets, the host is still the real boundary.

So the harness is good. The final safety layer is still containment.
