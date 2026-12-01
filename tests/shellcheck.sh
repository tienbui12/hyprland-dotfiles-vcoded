#!/usr/bin/env bash
# Syntax-check all shell scripts with bash -n (shellcheck unavailable offline).
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
for f in install.sh uninstall.sh backup.sh restore.sh install/common.sh; do
  if bash -n "$f" 2>/tmp/sherr; then
    echo "ok: $f"
  else
    echo "FAIL: $f"; cat /tmp/sherr; fail=1
  fi
done
exit $fail
