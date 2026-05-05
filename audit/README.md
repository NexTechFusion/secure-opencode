# Audit Output

This directory stores runtime policy and verification evidence for the secure OpenCode harness.

Expected files:
- `policy-events.jsonl` — one JSON event per line for blocks, detections, and result redaction
- `verify-report.json` — machine-readable verification summary
- `verify-report.md` — human-readable verification summary

These files are local evidence artifacts, not a replacement for real host or container logging.
