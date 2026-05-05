#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:-$PWD}"
BASE_DIR="/root/secure-opencode/harnessV2"
IMAGE="${SECURE_OPENCODE_CONTAINER_IMAGE:-secure-opencode-harnessv2}"
AUDIT_DIR="$BASE_DIR/audit"
NETWORK_MODE="none"
DRY_RUN="${DRY_RUN:-0}"

if [ "${SECURE_OPENCODE_ALLOW_NET:-0}" = "1" ]; then
  NETWORK_MODE="bridge"
fi

PROJECT_REALPATH="$(python3 - <<'PY' "$PROJECT_DIR"
import os,sys
print(os.path.realpath(sys.argv[1]))
PY
)"
mkdir -p "$AUDIT_DIR"

DOCKER_CMD=(
  docker run --rm -it
  --network "$NETWORK_MODE"
  -v "$PROJECT_REALPATH:/workspace"
  -v "$AUDIT_DIR:/audit"
  -v "$BASE_DIR:/harness:ro"
  -e SECURE_OPENCODE_AUDIT_DIR=/audit
  -e HOME=/tmp/opencode-home
  -e PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
)

for key in OPENAI_API_KEY ANTHROPIC_API_KEY GEMINI_API_KEY; do
  if [ -n "${!key:-}" ]; then
    DOCKER_CMD+=( -e "$key=${!key}" )
  fi
done

DOCKER_CMD+=(
  "$IMAGE"
  bash -lc '
    set -euo pipefail
    mkdir -p /tmp/opencode-home/.config/opencode/plugins /tmp/opencode-home/.config/opencode/agents
    cp /harness/opencode.container.strict.json /tmp/opencode-home/.config/opencode/opencode.json
    cp /harness/plugins/security-guard.js /tmp/opencode-home/.config/opencode/plugins/security-guard.js
    cp /harness/plugins/prompt-injection-guard.js /tmp/opencode-home/.config/opencode/plugins/prompt-injection-guard.js
    cp /harness/agents/research.md /tmp/opencode-home/.config/opencode/agents/research.md
    cp /harness/agents/review.md /tmp/opencode-home/.config/opencode/agents/review.md
    cd /workspace
    exec opencode /workspace
  '
)

python3 - <<'PY' "$AUDIT_DIR/policy-events.jsonl" "$PROJECT_REALPATH" "$IMAGE" "$NETWORK_MODE"
import json, os, sys, datetime
path, project_dir, image, network_mode = sys.argv[1:5]
os.makedirs(os.path.dirname(path), exist_ok=True)
with open(path, 'a') as f:
    f.write(json.dumps({
        'ts': datetime.datetime.utcnow().isoformat() + 'Z',
        'kind': 'container_launcher_start',
        'project_dir': project_dir,
        'image': image,
        'network_mode': network_mode,
    }) + '\n')
PY

if [ "$DRY_RUN" = "1" ]; then
  printf '%q ' "${DOCKER_CMD[@]}"
  printf '\n'
  exit 0
fi

exec "${DOCKER_CMD[@]}"
