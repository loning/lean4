#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [ "$1" = core ]; then
  gh run download 48319280169 -R leanprover/lean4 -n 'build-macOS aarch64' -D downloads/core
  archive=$(find downloads/core -name '*.tar.zst' -print -quit)
else
  archive=downloads/lean-4.36.0-rc1-darwin_aarch64.tar.zst
  curl -fLSs https://github.com/leanprover/lean4/releases/download/v4.36.0-rc1/lean-4.36.0-rc1-darwin_aarch64.tar.zst -o "$archive"
  printf '9fbb1102490bfcb64ee8650b2c13f31c01985003028486cde818fffaaa45129e  %s\n' "$archive" | shasum -a 256 -c
fi
test -f "$archive"
tar --zstd -xf "$archive" -C "toolchains/$1" --strip-components 1
"toolchains/$1/bin/lean" --version
