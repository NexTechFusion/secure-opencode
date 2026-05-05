# Audit Output

This directory stores runtime policy and verification evidence for the secure OpenCode harness.

Expected files:
- `policy-events.jsonl` — one JSON event per line for blocks, detections, verify runs, and completion gate decisions
- `verify-report.json` — machine-readable verification summary
- `verify-report.md` — human-readable verification summary
- `completion-state.json` — latest verify state recorded for completion gating
- `completion-blessing.json` — machine-readable “done is blessed” artifact
- `completion-blessing.md` — human-readable completion blessing

These files are local evidence artifacts, not a replacement for real host or container logging.
