#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="/root/secure-opencode/harnessV2"
DEST_DIR="/root/.config/opencode"
BACKUP_DIR="${DEST_DIR}/backup-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$DEST_DIR" "$DEST_DIR/plugins" "$DEST_DIR/agents" "/root/secure-opencode/harnessV2/audit"
mkdir -p "$BACKUP_DIR"

if [ -f "$DEST_DIR/opencode.json" ]; then
  cp "$DEST_DIR/opencode.json" "$BACKUP_DIR/opencode.json"
fi

if [ -f "$DEST_DIR/plugins/security-guard.js" ]; then
  cp "$DEST_DIR/plugins/security-guard.js" "$BACKUP_DIR/security-guard.js"
fi

if [ -f "$DEST_DIR/plugins/prompt-injection-guard.js" ]; then
  cp "$DEST_DIR/plugins/prompt-injection-guard.js" "$BACKUP_DIR/prompt-injection-guard.js"
fi

if [ -f "$DEST_DIR/agents/research.md" ]; then
  cp "$DEST_DIR/agents/research.md" "$BACKUP_DIR/research.md"
fi

if [ -f "$DEST_DIR/agents/review.md" ]; then
  cp "$DEST_DIR/agents/review.md" "$BACKUP_DIR/review.md"
fi

cp "$SRC_DIR/opencode.secure.json" "$DEST_DIR/opencode.json"
cp "$SRC_DIR/plugins/security-guard.js" "$DEST_DIR/plugins/security-guard.js"
cp "$SRC_DIR/plugins/prompt-injection-guard.js" "$DEST_DIR/plugins/prompt-injection-guard.js"
cp "$SRC_DIR/agents/research.md" "$DEST_DIR/agents/research.md"
cp "$SRC_DIR/agents/review.md" "$DEST_DIR/agents/review.md"

echo "Installed secure OpenCode profile with audit, prompt-injection guards, and review/research agents. Backup saved to: $BACKUP_DIR"
