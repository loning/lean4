#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
export TMPDIR="$root/tmp"
measure() {
  local group="$1" kind="$2" round="$3" tool="$4"
  LEAN_SYSROOT="$root/toolchains/$group" LEAN_PATH="$root/build/$group" \
    gtimeout -k 5 150 /usr/bin/time -l "$tool" DencilPacked -- dencilPackedNormalized931 largeNatBoundaries \
    > "evidence/warm-$group-$kind-$round.ndjson" 2> "evidence/warm-$group-$kind-$round.time"
}
for group in standalone core; do
  if [ "$group" = standalone ]; then
    original="$root/src/standalone/.lake/build/bin/lean4export"
    candidate="$root/src/standalone-pr52/.lake/build/bin/lean4export"
  else
    original="$root/build/core-baseline/run-leanexport"
    candidate="$root/build/core-candidate/run-leanexport"
  fi
  for round in 1 2 3 4 5; do
    if (( round % 2 )); then
      measure "$group" original "$round" "$original"
      measure "$group" candidate "$round" "$candidate"
    else
      measure "$group" candidate "$round" "$candidate"
      measure "$group" original "$round" "$original"
    fi
    cmp "evidence/warm-$group-original-1.ndjson" "evidence/warm-$group-original-$round.ndjson"
    cmp "evidence/warm-$group-original-$round.ndjson" "evidence/warm-$group-candidate-$round.ndjson"
  done
done
