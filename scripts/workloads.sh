#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p workloads
i=0
for name in pair64 wrap32 triple64 live_of wide64 live_dst mixed gap source edge8; do
  i=$((i+1))
  gcc -O2 -Wall -Wextra -Werror -DCASE=$i -no-pie -Wl,--emit-relocs bench/driver.c bench/kernel.S -o workloads/"$name"
  workloads/"$name"
done
for name in hash_staged hash_gcc; do
  flags=
  if [ "$name" = hash_staged ]; then flags=-DSTAGED; fi
  gcc -O2 -Wall -Wextra -Werror $flags -no-pie -Wl,--emit-relocs bench/hash.c -o workloads/"$name"
  workloads/"$name"
done
for name in guards copy_taken zero_test live_flags conflict partial alias64 negative; do
  i=$((i+1))
  gcc -O2 -Wall -Wextra -Werror -DCASE=$i -no-pie -Wl,--emit-relocs bench/driver.c bench/guards.S -o workloads/"$name"
  workloads/"$name"
done
