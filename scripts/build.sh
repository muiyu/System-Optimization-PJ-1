#!/bin/bash
# Build the exact upstream snapshot in an isolated directory.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
test -x "$root/.venv/bin/cmake" && test -x "$root/.venv/bin/ninja" || { echo "Set up .venv as described in README.md" >&2; exit 1; }
export PYTHONNOUSERSITE=1 PYTHONDONTWRITEBYTECODE=1
mkdir -p "$root/.migration/tmp"
export TMPDIR="$root/.migration/tmp"
export PATH="$root/.venv/bin:$PATH"
rev=1a35b54ddfe7df5995d96b4de0e1c29aba173fad
work=$(mktemp -d "${TMPDIR:-/tmp}/bolt-build.XXXXXXXX")
echo "Build directory $work"
cd "$work"
curl -fLSs --retry 3 "https://codeload.github.com/llvm/llvm-project/tar.gz/$rev" -o llvm.tar.gz
echo 'aee55bd4af4402638312bd19c99592d723ceb4e0f536550b2a4dea5637715f53  llvm.tar.gz' | sha256sum -c
tar -xmf llvm.tar.gz "llvm-project-$rev"/{bolt,llvm,cmake,third-party,runtimes,libc}
cd "llvm-project-$rev"
# The source archive has no .git directory. Ignore the enclosing project
# so git apply resolves paths from the extracted LLVM source root.
export GIT_CEILING_DIRECTORIES="$work"
git apply --check "$root/bolt-opt.patch"
git apply "$root/bolt-opt.patch"
test -f bolt/test/X86/fold-imul.s
test -f bolt/test/X86/inter-bb-const-prop.s
cmake -S llvm -B ../build -G Ninja -DPython3_EXECUTABLE="$root/.venv/bin/python" -DLLVM_ENABLE_PROJECTS=bolt \
  -DLLVM_TARGETS_TO_BUILD=X86 -DBOLT_ENABLE_RUNTIME=OFF -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_FLAGS_RELEASE="-O0 -DNDEBUG" -DLLVM_ENABLE_ZLIB=OFF -DLLVM_ENABLE_ZSTD=OFF \
  -DLLVM_USE_LINKER=gold -DLLVM_INCLUDE_TESTS=OFF -DLLVM_BUILD_TOOLS=OFF \
  -DLLVM_FORCE_VC_REVISION="$rev+bolt-opt" \
  -DLLVM_FORCE_VC_REPOSITORY=https://github.com/llvm/llvm-project.git
ninja -C ../build -j "${JOBS:-4}" llvm-bolt
mkdir -p "$root/bin"
cp llvm/LICENSE.TXT "$root/bin/LLVM-LICENSE.txt"
strip -o "$root/bin/llvm-bolt" ../build/bin/llvm-bolt
"$root/bin/llvm-bolt" --version
