#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
variant="${1:?expected core-baseline or core-candidate}"
source="${2:?expected the Lean source directory}"
bin="$root/toolchains/core/bin"
out="$root/build/$variant"
mkdir -p "$out/LeanExport/Scan"
export TMPDIR="$root/tmp"
export LEAN_PATH="$out"
python3 - "$root/toolchains/core/lib/lean" "$out" <<'LINK'
from pathlib import Path
import sys
library, overlay = map(Path, sys.argv[1:])
for origin in (library / "LeanExport").rglob("*"):
    target = overlay / origin.relative_to(library)
    if origin.is_dir():
        target.mkdir(exist_ok=True)
    elif origin.relative_to(library / "LeanExport").as_posix().split(".")[0] not in {"Basic", "Scan/Writer"}:
        if not target.is_symlink() and not target.exists():
            target.symlink_to(origin)
LINK
"$bin/lean" -R "$source" -o "$out/LeanExport/Scan/Writer.olean" -c "$out/Writer.c" "$source/LeanExport/Scan/Writer.lean"
"$bin/lean" -R "$source" -o "$out/LeanExport/Basic.olean" -c "$out/Basic.c" "$source/LeanExport/Basic.lean"
"$bin/lean" -R "$source" -c "$out/Main.c" "$source/LeanExport.lean"
"$bin/leanc" -O3 -o "$out/run-leanexport" "$out/Main.c" "$out/Basic.c" "$out/Writer.c" -lLeanExport
