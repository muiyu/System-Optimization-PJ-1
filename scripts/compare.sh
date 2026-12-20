#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
set -eu
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
for f in live_of wide64 live_dst mixed gap source hash_gcc live_flags conflict partial alias64; do
 for option in off on; do
  flag=
  if [ "$option" = on ]; then flag="--x86-fold-imul --inter-bb-const-prop"; fi
  bin/llvm-bolt "workloads/$f" --lite=0 --no-threads --bolt-info=0 --peepholes=none $flag -o "$d/$option" >/dev/null 2>&1
 done
 cmp "$d/off" "$d/on"
 echo "cmp PASS $f"
done
