#!/bin/bash
# Run the RUN lines in the patch using the selected LLVM tools.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
export PATH="$root/bin:$PATH"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
for test in fold-imul inter-bb-const-prop; do
  awk -v file="b/bolt/test/X86/$test.s" '
    /^diff --git/ {active=0}
    /^\+\+\+ / {active=($2==file); next}
    active && /^\+/ {print substr($0,2)}
  ' "$root/bolt-opt.patch" >"$test.s"
  test -s "$test.s"
done
cp fold-imul.s input.s
llvm-mc -filetype=obj -triple x86_64-unknown-linux input.s -o input.o
ld.lld --emit-relocs input.o -o input.exe
llvm-bolt input.exe --lite=0 --peepholes=none -o input.off
llvm-objdump -d --no-print-imm-hex input.off | FileCheck input.s --check-prefix=OFF
llvm-bolt input.exe --lite=0 --peepholes=none --x86-fold-imul -o input.on | FileCheck input.s --check-prefix=LOG
llvm-objdump -d --no-print-imm-hex input.on | FileCheck input.s
echo 'PASS fold-imul.s'
llvm-mc -filetype=obj -triple x86_64-unknown-linux inter-bb-const-prop.s -o cfg.o
ld.lld --emit-relocs cfg.o -o cfg.exe
llvm-bolt cfg.exe --lite=0 --bolt-info=0 -o cfg.off
llvm-bolt cfg.exe --lite=0 --bolt-info=0 --inter-bb-const-prop --redundant-branch-elimination=0 -o cfg.analysis | FileCheck inter-bb-const-prop.s --check-prefix=PROBE
cmp cfg.off cfg.analysis
llvm-bolt cfg.exe --lite=0 --inter-bb-const-prop -o cfg.on | FileCheck inter-bb-const-prop.s --check-prefix=LOG
llvm-objdump -d --no-print-imm-hex cfg.on | FileCheck inter-bb-const-prop.s
echo 'PASS inter-bb-const-prop.s'
