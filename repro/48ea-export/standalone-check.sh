#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
export PATH="$root/toolchains/standalone/bin:$PATH"
export TMPDIR="$root/tmp"
for dir in standalone standalone-pr52; do
  (
    cd "$root/src/$dir"
    lake build
    lake test
  ) > "evidence/$dir-lake.log" 2>&1
done
