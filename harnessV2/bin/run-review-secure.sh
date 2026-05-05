#!/usr/bin/env bash
set -euo pipefail
exec /root/secure-opencode/harnessV2/bin/run-role-secure.sh review "${1:-$PWD}"
