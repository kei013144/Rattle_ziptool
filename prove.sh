#!/bin/bash
# Builds Rattle's own compiler once, which takes hours, and then builds rzip with its proofs checked.
# Everything it downloads stays in ./build, apart from Bazel's cache.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

commit=3237c1496bb7566637d2bacf51c67d8c984d4e56
rattle=$PWD/build/rattle-full

command -v cargo > /dev/null || { echo "error: install rustup first, see README.md" >&2; exit 1; }
command -v bazel > /dev/null || { echo "error: install Bazelisk as bazel first, see README.md" >&2; exit 1; }

# This is apart from build.sh's copy, which has a patch.
if [ ! -d "$rattle/.git" ]; then
  git init -q "$rattle"
  git -C "$rattle" remote add origin https://github.com/anthropics/rattle
  git -C "$rattle" fetch -q --depth 1 origin "$commit"
  git -C "$rattle" checkout -q "$commit"
fi
if [ ! -x "$rattle/rattle/build/rattle" ]; then
  (cd "$rattle/antt" && rustup target add x86_64-unknown-linux-musl)
  (cd "$rattle/rattle" && ./bootstrap.sh)
fi

bazel build //:rzip
install -m 755 bazel-bin/rzip build/rzip-proved
echo "Built build/rzip-proved"
