#!/usr/bin/env bash
set -euo pipefail
exec /root/secure-opencode/harnessV2/bin/run-role-secure.sh build "${1:-$PWD}"
