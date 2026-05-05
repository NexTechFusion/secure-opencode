#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:-$PWD}"
SECURE_CONFIG="/root/secure-opencode/harnessV2/opencode.secure.json"
TMP_HOME="$(mktemp -d)"
trap 'rm -rf "$TMP_HOME"' EXIT

AUDIT_DIR="/root/secure-opencode/harnessV2/audit"

mkdir -p "$TMP_HOME/.config/opencode/plugins" "$TMP_HOME/.config/opencode/agents" "$AUDIT_DIR"
cp "$SECURE_CONFIG" "$TMP_HOME/.config/opencode/opencode.json"
cp "/root/secure-opencode/harnessV2/plugins/security-guard.js" "$TMP_HOME/.config/opencode/plugins/security-guard.js"
cp "/root/secure-opencode/harnessV2/plugins/prompt-injection-guard.js" "$TMP_HOME/.config/opencode/plugins/prompt-injection-guard.js"
cp "/root/secure-opencode/harnessV2/agents/research.md" "$TMP_HOME/.config/opencode/agents/research.md"
cp "/root/secure-opencode/harnessV2/agents/review.md" "$TMP_HOME/.config/opencode/agents/review.md"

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
