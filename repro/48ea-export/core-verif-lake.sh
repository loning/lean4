#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
proofs="$root/src/core/tests/verif"
export TMPDIR="$root/tmp"
export LAKE_OVERRIDE_LEAN=true
export LEAN_SYSROOT="$root/build/sysroot-candidate-bin"
export PATH="$root/toolchains/core/bin:$PATH"
python3 - "$root/toolchains/core" "$LEAN_SYSROOT" "$root/build/core-candidate" <<'LINK'
from pathlib import Path
import shutil, sys
source, overlay, candidate = map(Path, sys.argv[1:])
for relative, excluded in [(Path("."), {"bin", "lib"}), (Path("bin"), {"lean"}), (Path("lib"), {"lean"}), (Path("lib/lean"), {"LeanExport"})]:
    dest = overlay / relative
    dest.mkdir(parents=True, exist_ok=True)
    for entry in (source / relative).iterdir():
        target = dest / entry.name
        if entry.name not in excluded and not target.is_symlink():
            target.symlink_to(entry)
shutil.copy2(source / "bin/lean", overlay / "bin/lean")
export_modules = overlay / "lib/lean/LeanExport"
if not export_modules.is_symlink():
    export_modules.symlink_to(candidate / "LeanExport")
LINK
verify="$root/build/lake-verif-candidate-bin"
mkdir -p "$verify"
cp "$proofs/lakefile.toml" "$proofs/lean-toolchain" "$verify/"
cp -R "$proofs/Verif" "$verify/"
cd "$verify"
lake env printenv LEAN_SYSROOT
"$LEAN_SYSROOT/bin/lean" --print-prefix
lake build --wfail Verif.LeanExport.Main
