#!/usr/bin/env bash
set -euo pipefail

ROLE="${1:-build}"
PROJECT_DIR="${2:-$PWD}"
BASE_DIR="/root/secure-opencode/harnessV2"
SECURE_CONFIG="$BASE_DIR/opencode.secure.json"
TMP_HOME="$(mktemp -d)"
trap 'rm -rf "$TMP_HOME"' EXIT

AUDIT_DIR="$BASE_DIR/audit"
mkdir -p "$TMP_HOME/.config/opencode/plugins" "$TMP_HOME/.config/opencode/agents" "$AUDIT_DIR"
cp "$SECURE_CONFIG" "$TMP_HOME/.config/opencode/opencode.json"
cp "$BASE_DIR/plugins/security-guard.js" "$TMP_HOME/.config/opencode/plugins/security-guard.js"
cp "$BASE_DIR/plugins/prompt-injection-guard.js" "$TMP_HOME/.config/opencode/plugins/prompt-injection-guard.js"
cp "$BASE_DIR/agents/research.md" "$TMP_HOME/.config/opencode/agents/research.md"
cp "$BASE_DIR/agents/review.md" "$TMP_HOME/.config/opencode/agents/review.md"

python3 - <<'PY' "$TMP_HOME/.config/opencode/opencode.json" "$ROLE"
import json, sys
path, role = sys.argv[1:3]
with open(path) as f:
    cfg = json.load(f)
agent = cfg.setdefault('agent', {})
build = agent.setdefault('build', {})
base_perm = build.setdefault('permission', {})

if role == 'build':
    build['description'] = 'Default secure build agent for local coding tasks'
    build['mode'] = 'primary'
    base_perm['webfetch'] = 'deny'
    base_perm['websearch'] = 'deny'
    base_perm['mcp_*'] = 'deny'
elif role == 'research':
    build['description'] = 'Primary secure research mode: read and web inspection without edits or bash'
    build['mode'] = 'primary'
    build['permission'] = {
        'edit': 'deny',
        'bash': 'deny',
        'webfetch': 'ask',
        'websearch': 'ask',
        'mcp_*': 'deny',
    }
elif role == 'review':
    build['description'] = 'Primary secure review mode: read-only analysis plus controlled verification commands'
    build['mode'] = 'primary'
    build['permission'] = {
        'edit': 'deny',
        'webfetch': 'deny',
        'websearch': 'deny',
        'mcp_*': 'deny',
        'bash': {
            '*': 'deny',
            'git status': 'allow',
            'git status *': 'allow',
            'git diff': 'allow',
            'git diff *': 'allow',
            'git log *': 'allow',
            'git show *': 'allow',
            'grep *': 'allow',
            'rg *': 'allow',
            'npm test *': 'allow',
            'pnpm test *': 'allow',
            'bun test *': 'allow',
            'npm run lint *': 'allow',
            'pnpm run lint *': 'allow',
            'bun run lint *': 'allow',
        }
    }
else:
    raise SystemExit(f'Unknown role: {role}. Expected build, research, or review.')

with open(path, 'w') as f:
    json.dump(cfg, f, indent=2)
PY

python3 - <<'PY' "$AUDIT_DIR/policy-events.jsonl" "$ROLE" "$PROJECT_DIR"
import json, os, sys, datetime
path, role, project_dir = sys.argv[1:4]
os.makedirs(os.path.dirname(path), exist_ok=True)
with open(path, 'a') as f:
    f.write(json.dumps({
        'ts': datetime.datetime.utcnow().isoformat() + 'Z',
        'kind': 'role_launcher_start',
        'role': role,
        'project_dir': os.path.realpath(project_dir),
    }) + '\n')
PY

exec env -i \
  HOME="$TMP_HOME" \
  PATH="$PATH" \
  TERM="${TERM:-xterm-256color}" \
  LANG="${LANG:-C.UTF-8}" \
  LC_ALL="${LC_ALL:-C.UTF-8}" \
  SECURE_OPENCODE_AUDIT_DIR="$AUDIT_DIR" \
  OPENAI_API_KEY="${OPENAI_API_KEY:-}" \
  ANTHROPIC_API_KEY="${ANTHROPIC_API_KEY:-}" \
  GEMINI_API_KEY="${GEMINI_API_KEY:-}" \
  opencode "$PROJECT_DIR"
