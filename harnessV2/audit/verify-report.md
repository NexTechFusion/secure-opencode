# Secure OpenCode Verify Report

- Timestamp: 2026-05-05T16:39:05Z
- Target dir: /root/secure-opencode/harnessV2
- Status: pass
- Pass: 20
- Fail: 0
- Skip: 1
- Policy events logged: 69
- Deep verify mode: 1

## Results
- [pass] security-guard syntax: ok
- [pass] prompt-injection-guard syntax: ok
- [pass] secure-opencode launcher shell syntax: ok
- [pass] install script shell syntax: ok
- [pass] verify script shell syntax: ok
- [pass] mark-done script shell syntax: ok
- [pass] run-role script shell syntax: ok
- [pass] run-build script shell syntax: ok
- [pass] run-research script shell syntax: ok
- [pass] run-review script shell syntax: ok
- [pass] run-containerized script shell syntax: ok
- [pass] security-guard behavioral checks: blocks sensitive reads + localhost curl and redacts secrets
- [pass] prompt-injection behavioral checks: detects hostile content and allows benign content
- [pass] role artifacts present: review agent and explicit role launchers exist
- [pass] container artifacts present: strict contained config, Dockerfile, and container launcher exist
- [pass] deep fixture corpus present: malicious and benign regression fixtures exist
- [pass] deep prompt-injection corpus checks: malicious fixtures block and benign fixtures pass
- [pass] deep security corpus checks: internal URL and interpreter secret-read fixtures block
- [skip] repo dirty check: not a git repo
- [pass] secret pattern scan: no high-signal secret patterns found
- [pass] secure config posture: ask-by-default and core denials still intact

