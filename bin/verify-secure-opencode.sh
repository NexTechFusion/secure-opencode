#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-$PWD}"
AUDIT_DIR="${SECURE_OPENCODE_AUDIT_DIR:-/root/secure-opencode/audit}"
REPORT_JSON="$AUDIT_DIR/verify-report.json"
REPORT_MD="$AUDIT_DIR/verify-report.md"
POLICY_EVENTS="$AUDIT_DIR/policy-events.jsonl"

mkdir -p "$AUDIT_DIR"

pass_count=0
fail_count=0
skip_count=0
RESULTS_JSON="[]"
RESULTS_MD=""

json_escape() {
  python3 - <<'PY' "$1"
import json,sys
print(json.dumps(sys.argv[1]))
PY
}

add_result() {
  local status="$1"
  local name="$2"
  local detail="$3"
  local escaped_name escaped_detail
  escaped_name="$(json_escape "$name")"
  escaped_detail="$(json_escape "$detail")"
  RESULTS_JSON="$(python3 - <<'PY' "$RESULTS_JSON" "$status" "$escaped_name" "$escaped_detail"
import json,sys
arr=json.loads(sys.argv[1])
status=sys.argv[2]
name=json.loads(sys.argv[3])
detail=json.loads(sys.argv[4])
arr.append({"status":status,"name":name,"detail":detail})
print(json.dumps(arr))
PY
)"
  RESULTS_MD+="- [${status}] ${name}: ${detail}
"
  case "$status" in
    pass) pass_count=$((pass_count+1)) ;;
    fail) fail_count=$((fail_count+1)) ;;
    skip) skip_count=$((skip_count+1)) ;;
  esac
}

run_check() {
  local name="$1"
  shift
  if "$@"; then
    add_result pass "$name" "ok"
  else
    add_result fail "$name" "failed"
  fi
}

cd "$TARGET_DIR"

run_check "security-guard syntax" node --check /root/secure-opencode/plugins/security-guard.js
run_check "prompt-injection-guard syntax" node --check /root/secure-opencode/plugins/prompt-injection-guard.js
run_check "secure-opencode launcher shell syntax" bash -n /root/secure-opencode/bin/secure-opencode.sh
run_check "install script shell syntax" bash -n /root/secure-opencode/bin/install-secure-opencode.sh
run_check "verify script shell syntax" bash -n /root/secure-opencode/bin/verify-secure-opencode.sh

if [ -d /root/secure-opencode/.git ]; then
  if git -C /root/secure-opencode status --short | grep -q .; then
    add_result pass "repo dirty check" "changes present and visible for review"
  else
    add_result pass "repo dirty check" "working tree clean"
  fi
else
  add_result skip "repo dirty check" "not a git repo"
fi

if command -v rg >/dev/null 2>&1; then
  if rg -n --hidden --glob '!*.git' '(AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}|-----BEGIN [A-Z ]+PRIVATE KEY-----)' /root/secure-opencode >/tmp/secure-opencode-secret-scan.txt 2>/dev/null; then
    add_result fail "secret pattern scan" "possible secret material matched; see /tmp/secure-opencode-secret-scan.txt"
  else
    add_result pass "secret pattern scan" "no high-signal secret patterns found"
  fi
else
  add_result skip "secret pattern scan" "rg not installed"
fi

if [ -f /root/secure-opencode/opencode.secure.json ]; then
  if python3 - <<'PY'
import json
with open('/root/secure-opencode/opencode.secure.json') as f:
    cfg=json.load(f)
assert cfg['permission']['*']=='ask'
assert cfg['permission']['bash']['git push *']=='deny'
assert cfg['permission']['read']['**/.env']=='deny'
print('ok')
PY
  then
    add_result pass "secure config posture" "ask-by-default and core denials still intact"
  else
    add_result fail "secure config posture" "expected policy constraints missing"
  fi
else
  add_result fail "secure config posture" "config file missing"
fi

policy_event_count=0
if [ -f "$POLICY_EVENTS" ]; then
  policy_event_count="$(wc -l < "$POLICY_EVENTS" | tr -d ' ')"
fi

summary_status="pass"
if [ "$fail_count" -gt 0 ]; then
  summary_status="fail"
fi

python3 - <<'PY' "$REPORT_JSON" "$summary_status" "$pass_count" "$fail_count" "$skip_count" "$policy_event_count" "$RESULTS_JSON"
import json,sys,datetime
report_path,status,passes,fails,skips,policy_events,results = sys.argv[1:8]
report = {
  "timestamp": datetime.datetime.utcnow().isoformat() + "Z",
  "status": status,
  "counts": {
    "pass": int(passes),
    "fail": int(fails),
    "skip": int(skips),
  },
  "policy_event_count": int(policy_events),
  "results": json.loads(results),
}
with open(report_path, 'w') as f:
  json.dump(report, f, indent=2)
PY

cat > "$REPORT_MD" <<EOF
# Secure OpenCode Verify Report

- Timestamp: $(date -u +%Y-%m-%dT%H:%M:%SZ)
- Target dir: $TARGET_DIR
- Status: $summary_status
- Pass: $pass_count
- Fail: $fail_count
- Skip: $skip_count
- Policy events logged: $policy_event_count

## Results
$RESULTS_MD
EOF

cat "$REPORT_MD"

if [ "$summary_status" = "fail" ]; then
  exit 1
fi
