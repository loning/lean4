# Reproduce the Dencil decimal-writer comparison

The fixture contains the exact 112,015-bit natural literal from `Degree71.tables.packedNormalized_931`, a generated declaration in the formal proof of the degree-71 case of Dencil’s endpoint-minimum conjecture. The standalone module preserves the integer and adds boundary cases at powers of ten and at the UInt64 limit. It can be compiled without Mathlib. The fixture verifies the writer for these literals. The original mathematical declaration and the full proof have larger dependency closures. [Dencil Conjecture 24.1](https://arxiv.org/html/2612.04540v1#S24.Thmtheorem1) · [Source at the frozen TrureTuring revision](https://github.com/the-omega-institute/trureturing/blob/f7dd4bf063b4a6460155178b45e0a74951cffd26/D5/S3/Analytic/Polynomial/DencilConjectureTwentyFourOne/Degree71/Tables.lean)

On Darwin arm64 the original and changed core writers were compiled with the same `leanc -O3` and the same Lean 4.38.0-pre distribution. Of five warmed, alternating pairs, the median elapsed time was 0.74 s for the original and 0.26 s for the change. Each complete stream was 48,211 bytes with SHA-256 `94c3be539d479c3f637c4f00accc050a1ae0519ce7864ba4022a0a6f3288032a` and passed `cmp`. Lean's default kernel accepted the export and Con-ron accepted all seven declarations in verified mode. A clean `lake build --wfail Verif.LeanExport.Main` against the modified writer completed 42 jobs.

I also tested standalone master and the existing lean4export #52 patch reapplied to that master using their pinned Lean 4.36.0-rc1. Both passed `lake build` and `lake test`. On this input the five-pair medians were 0.46 s and 0.24 s. Their complete streams were 47,946 bytes with SHA-256 `20bedbc2418a2c3014f1ffd6fdf8d7252feffd2e6747f7da0841d612cf3ab68b`. [Standalone proposal](https://github.com/leanprover/lean4export/pull/52) · [Lean discussion](https://github.com/leanprover/lean4/issues/5771)

From this directory, with Git, GitHub CLI, Python 3, zstd support in tar, GNU timeout and Darwin `/usr/bin/time`:

```bash
set -euo pipefail
export TMPDIR="$PWD/tmp"
mkdir -p "$TMPDIR" downloads src evidence build/{core,standalone} toolchains/{core,standalone}
bash download-toolchains.sh core
bash download-toolchains.sh standalone
git clone https://github.com/loning/lean4.git src/core
git -C src/core checkout aa19b037dd09befc28b4d8f8f09e1abb204a999d
git clone https://github.com/leanprover/lean4export.git src/standalone
git -C src/standalone checkout 26cd00e9c7aee06dffe313226ada0edafb58a717
git -C src/standalone fetch origin refs/pull/52/head
git -C src/standalone worktree add --detach ../standalone-pr52 HEAD
git -C src/standalone-pr52 cherry-pick -x 21deacbe092fdc37254d5c60ede578d3d595fe35
bash standalone-check.sh
for toolchain in core standalone; do
  "toolchains/$toolchain/bin/lean" -R fixture \
    -o "build/$toolchain/DencilPacked.olean" fixture/DencilPacked.lean
done
bash core-native.sh core-baseline "$PWD/toolchains/core/src/lean"
bash core-native.sh core-candidate "$PWD/src/core/src"
bash warm-pairs.sh
toolchains/core/bin/leanchecker --from-export evidence/warm-core-candidate-1.ndjson
toolchains/core/bin/con-ron --verified --jobs=1 evidence/warm-core-candidate-1.ndjson
bash core-verif-lake.sh
```

The core toolchain download uses macOS arm64 artifact 16297376441 from upstream run 48319280169. Check that `lean --version` reports `cfcc9e005f886bca1189dc4224f42be329a65a0f`. If the artifact expires, build and package that revision using Lean's documented release build. [Pinned CI run](https://github.com/leanprover/lean4/actions/runs/48319280169) · [Lean build documentation](https://github.com/leanprover/lean4/blob/cfcc9e005f886bca1189dc4224f42be329a65a0f/doc/dev/index.md)
