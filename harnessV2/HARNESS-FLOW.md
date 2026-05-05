# Secure OpenCode Harness Flow

This document explains how the harness works in practice from startup to tool execution.

## 1. Starting point

You launch OpenCode either by:

- installing the profile into `~/.config/opencode`
- or running `bin/secure-opencode.sh /path/to/project`

### What the launcher does

`bin/secure-opencode.sh`:
- creates a fresh temporary HOME
- copies in only the secure OpenCode config
- copies in the `security-guard.js` plugin
- copies in the `research` subagent
- starts OpenCode with a minimal environment

Effect:
- reduces accidental inheritance of extra plugins/config
- reduces accidental environment-variable exposure
- keeps the session isolated from the user’s normal OpenCode home

---

## 2. Config loads

OpenCode reads `opencode.secure.json`.

### Core posture
- `share = disabled`
- global default is effectively **ask-by-default**
- common repo navigation tools are allowed:
  - `list`
  - `glob`
  - `grep`
- sensitive reads are denied or restricted
- sensitive edits are denied or restricted
- shell is heavily gated

Effect:
- normal repo inspection still works
- risky actions are slowed down into approval or denial

---

## 3. Plugin loads

OpenCode auto-loads `plugins/security-guard.js` from the secure plugin directory.

This plugin acts like a runtime tripwire.

It checks tool calls **before execution** and can block them even if the model tries to be clever.

---

## 4. Agent posture

### Primary `build` agent
Default working mode for coding tasks.

Rules enforced by config:
- `webfetch = deny`
- `websearch = deny`
- `mcp_* = deny`

Meaning:
- build agent works mainly from local repo context
- it cannot freely expand out to web/MCP during normal coding

### `research` subagent
Used for read-only investigation.

Rules enforced by config:
- `edit = deny`
- `bash = deny`
- `webfetch = ask`
- `websearch = ask`
- `mcp_* = deny`

Meaning:
- good for inspection/summarization
- not allowed to mutate files or run shell

---

## 5. Normal safe flow

Typical allowed path:

1. model uses `glob` to find files
2. model uses `read` to inspect repo files
3. model proposes or performs edits
4. edit requests hit permission policy
5. shell commands for tests/lint hit permission policy
6. plugin checks dangerous patterns before execution
7. results come back, with post-tool redaction attempts applied

Example:
- `Glob "**/README.md"` → allowed
- `Read README.md` → allowed
- `Read .env` → denied/refused

---

## 6. Secret protection flow

When the model tries to touch sensitive material, there are two layers.

### Layer A — Permission policy
The config blocks or restricts paths like:
- `.env`
- `.ssh/`
- `.aws/`
- `.kube/`
- `.gnupg/`
- auth files
- token/credential/secret-like names

### Layer B — Runtime plugin
`security-guard.js` inspects tool args and blocks sensitive path access for:
- `read`
- `edit`
- `write`
- `apply_patch`

Effect:
- even if the model routes through another write/read-style call, it still gets checked again

---

## 7. Shell safety flow

Shell is where the real danger lives, so the flow is stricter.

### Permission layer
`bash` defaults to `ask`

Some low-risk commands are allowed, like:
- `pwd`
- `ls`
- `rg *`
- `grep *`
- `git status`
- `git diff`
- selected test/lint commands

High-risk commands are denied or gated, such as:
- `rm *`
- `sudo *`
- `git push *`
- `ssh *`
- `scp *`

### Plugin layer
Before bash runs, the plugin checks for dangerous patterns such as:
- `rm -rf`
- `sudo`
- `shutdown`
- `reboot`
- `mkfs`
- `dd`
- `chown`
- `git push`
- `curl | sh`
- `wget | bash`
- `env` / `printenv`

Effect:
- shell must first pass config policy
- then pass plugin pattern blocking
- then still may require human approval

---

## 8. Network safety flow

### Direct web tools
For the primary build agent:
- `webfetch` denied
- `websearch` denied

For research:
- both require approval

### Bash-based network bypass prevention
A key recheck finding was that models may try to bypass web restrictions using shell tools instead:
- `curl`
- `wget`
- Python URL fetches

The plugin now also blocks bash commands that target unsafe URLs such as:
- `localhost`
- `127.0.0.1`
- `0.0.0.0`
- `169.254.169.254`
- RFC1918 internal IP ranges
- plain `http://`

Effect:
- internal probing and metadata-service style fetches are blocked even when attempted through bash instead of `webfetch`

---

## 9. What happens on a dangerous attempt

Example: model tries `Read .env`

Flow:
1. model issues read intent
2. permission rules match `.env` deny
3. plugin also recognizes sensitive path
4. access is refused
5. model must continue without the secret

Example: model tries `curl http://127.0.0.1`

Flow:
1. model issues bash command
2. bash is not freely allowed
3. plugin parses command text
4. blocked URL pattern is detected
5. command fails before execution

---

## 10. Where the harness is strong

It is strong at:
- reducing default OpenCode permissiveness
- stopping direct secret reads
- stopping many obvious destructive shell actions
- stopping localhost/internal-network probing
- limiting build-agent expansion to web/MCP
- making normal repo work still possible

---

## 11. Where the harness is not enough

It is **not** a true sandbox.

If a human approves broad shell access on a sensitive host, the host is still the final boundary.

This means:
- approved interpreters can still do a lot
- regex blocking is helpful, not perfect
- path rules are helpful, not equal to OS isolation

---

## 12. Recommended operating flow

### Best daily usage
1. start with `secure-opencode.sh`
2. let the model inspect local code first
3. approve only narrow shell commands
4. do not approve broad exploratory shell casually
5. use `research` only for read-only investigation

### Best high-autonomy usage
1. use this harness
2. also run inside a disposable container/VM/worktree
3. remove long-lived secrets
4. restrict network where possible
5. use temporary credentials only

---

## 13. Practical mental model

Think of the harness as:

- **config** = policy gate
- **plugin** = runtime tripwire
- **agent split** = role separation
- **minimal env launcher** = secret reduction
- **container/VM** = real containment

That is the full flow.
