#!/bin/bash
# Builds rzip with Rattle's stage 0, which needs no Rattle compiler, and so checks no proofs.
# Everything it downloads and writes stays in ./build.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

commit=3237c1496bb7566637d2bacf51c67d8c984d4e56
root=$PWD
rattle=$root/build/rattle

command -v cargo > /dev/null || { echo "error: install rustup first, see README.md" >&2; exit 1; }

if [ ! -d "$rattle/.git" ]; then
  git init -q "$rattle"
  git -C "$rattle" remote add origin https://github.com/anthropics/rattle
fi
git -C "$rattle" fetch -q --depth 1 origin "$commit"
git -C "$rattle" checkout -q -f "$commit"
git -C "$rattle" apply "$root/patches/mkdir.patch"

cd "$rattle/rattle"
antt=$PWD/build/cargo/release/antt
if [ ! -x "$antt" ]; then
  (cd ../antt && rustup target add x86_64-unknown-linux-musl)
  bash -euo pipefail -c 'source bootstrap/steps.sh; build_antt'
fi

library=$PWD/library zlib=$PWD/examples/zlib
cat > "$root/build/crates" <<END
core $library/core/src/lib.rt
os $library/os/src/lib.rt
access $library/access/src/lib.rt os
heap $library/heap/src/lib.rt os
global $library/global/src/lib.rt
alloc $library/alloc/src/lib.rt global
std $library/std/src/lib.rt os access heap global alloc
format $zlib/format/src/lib.rt std
lemmas $zlib/lemmas/src/lib.rt std format
bytes $zlib/bytes/src/lib.rt std format lemmas
common $zlib/common/src/lib.rt std format lemmas bytes
inflate $zlib/inflate/src/lib.rt std format lemmas bytes common
rzip $root/src/main.rt std format lemmas bytes common inflate
END

# Stage 0 reuses the folder that it works in, so a changed source needs a new one.
sum=$(cat "$root"/src/*.rt | sha256sum | cut -c -16)
mkdir -p "$root/build/work-$sum"
PATH=$(dirname "$antt"):$PATH ANTT=$antt ANTT_CACHE_DIR=$root/build/antt-cache \
  WORK=$root/build/work-$sum JOBS=${JOBS:-4} \
  reference/stage0/stage0.sh --unproved "$root/build/crates" "$root/build/rzip"
echo "Built build/rzip"
