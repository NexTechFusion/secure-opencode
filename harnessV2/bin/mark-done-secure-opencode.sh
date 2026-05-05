#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-$PWD}"
AUDIT_DIR="${SECURE_OPENCODE_AUDIT_DIR:-/root/secure-opencode/harnessV2/audit}"
COMPLETION_STATE_JSON="$AUDIT_DIR/completion-state.json"
REPORT_JSON="$AUDIT_DIR/verify-report.json"
BLESSING_JSON="$AUDIT_DIR/completion-blessing.json"
BLESSING_MD="$AUDIT_DIR/completion-blessing.md"
POLICY_EVENTS="$AUDIT_DIR/policy-events.jsonl"
MAX_VERIFY_AGE_SECONDS="${MAX_VERIFY_AGE_SECONDS:-3600}"

mkdir -p "$AUDIT_DIR"

fingerprint_target() {
  python3 - <<'PY' "$1"
import hashlib, os, sys
root = os.path.realpath(sys.argv[1])
parts = []
for current, dirs, files in os.walk(root):
    rel_current = os.path.relpath(current, root)
    dirs[:] = sorted(d for d in dirs if d not in {'.git'} and not (rel_current == '.' and d == 'audit'))
    for name in sorted(files):
        rel = os.path.relpath(os.path.join(current, name), root)
        if rel.startswith('audit' + os.sep):
            continue
        st = os.stat(os.path.join(current, name))
        parts.append(f"{rel}\t{st.st_size}\t{int(st.st_mtime_ns)}")
print(hashlib.sha256("\n".join(parts).encode()).hexdigest())
PY
}

TARGET_REALPATH="$(python3 - <<'PY' "$TARGET_DIR"
import os,sys
print(os.path.realpath(sys.argv[1]))
PY
)"
CURRENT_FINGERPRINT="$(fingerprint_target "$TARGET_REALPATH")"
NOW_EPOCH="$(date -u +%s)"

python3 - <<'PY' "$COMPLETION_STATE_JSON" "$REPORT_JSON" "$TARGET_REALPATH" "$CURRENT_FINGERPRINT" "$MAX_VERIFY_AGE_SECONDS" "$NOW_EPOCH" "$BLESSING_JSON" "$BLESSING_MD" "$POLICY_EVENTS"
import datetime, json, os, sys
(
  state_path,
  report_path,
  target_dir,
  current_fingerprint,
  max_age,
  now_epoch,
  blessing_json,
  blessing_md,
  policy_events,
) = sys.argv[1:10]

if not os.path.exists(state_path):
  raise SystemExit(f"Missing completion state: {state_path}. Run verify first.")
if not os.path.exists(report_path):
  raise SystemExit(f"Missing verify report: {report_path}. Run verify first.")

with open(state_path) as f:
  state = json.load(f)
with open(report_path) as f:
  report = json.load(f)

verify_status = state.get('verify_status')
verify_epoch = int(state.get('verify_epoch', 0))
now_epoch = int(now_epoch)
max_age = int(max_age)
state_target = os.path.realpath(state.get('target_dir', ''))
state_fingerprint = state.get('target_fingerprint')
report_status = report.get('status')
report_target = os.path.realpath(report.get('target_dir', ''))
report_fingerprint = report.get('target_fingerprint')
report_verify_epoch = int(report.get('verify_epoch', 0))

errors = []
if verify_status != 'pass' or report_status != 'pass':
  errors.append('latest verify status is not pass')
if state_target != target_dir or report_target != target_dir:
  errors.append('verify evidence target does not match current target dir')
if state_fingerprint != current_fingerprint or report_fingerprint != current_fingerprint:
  errors.append('target contents changed after verify; rerun verify')
if report_verify_epoch != verify_epoch:
  errors.append('completion state and verify report are out of sync')
if now_epoch - verify_epoch > max_age:
  errors.append(f'verify evidence is stale (> {max_age}s old)')

os.makedirs(os.path.dirname(policy_events), exist_ok=True)
if errors:
  event = {
    'ts': datetime.datetime.utcnow().isoformat() + 'Z',
    'kind': 'completion_gate_denied',
    'target_dir': target_dir,
    'errors': errors,
    'verify_epoch': verify_epoch,
  }
  with open(policy_events, 'a') as f:
    f.write(json.dumps(event) + '\n')
  raise SystemExit('Completion gate denied: ' + '; '.join(errors))

blessing = {
  'timestamp': datetime.datetime.utcnow().isoformat() + 'Z',
  'status': 'pass',
  'target_dir': target_dir,
  'target_fingerprint': current_fingerprint,
  'verify_epoch': verify_epoch,
  'verify_age_seconds': now_epoch - verify_epoch,
  'verify_report': report_path,
  'completion_state': state_path,
}
with open(blessing_json, 'w') as f:
  json.dump(blessing, f, indent=2)
with open(blessing_md, 'w') as f:
  f.write('# Secure OpenCode Completion Blessing\n\n')
  f.write(f'- Timestamp: {blessing["timestamp"]}\n')
  f.write(f'- Status: {blessing["status"]}\n')
  f.write(f'- Target dir: {target_dir}\n')
  f.write(f'- Verify age seconds: {blessing["verify_age_seconds"]}\n')
  f.write(f'- Verify report: {report_path}\n')
  f.write(f'- Completion state: {state_path}\n')

with open(policy_events, 'a') as f:
  f.write(json.dumps({
    'ts': datetime.datetime.utcnow().isoformat() + 'Z',
    'kind': 'completion_gate_passed',
    'target_dir': target_dir,
    'target_fingerprint': current_fingerprint,
    'verify_epoch': verify_epoch,
    'verify_age_seconds': now_epoch - verify_epoch,
  }) + '\n')

print(open(blessing_md).read())
PY
