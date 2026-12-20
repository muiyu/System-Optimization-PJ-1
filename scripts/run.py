#!/usr/bin/python3
import argparse
import csv
import hashlib
import os
from pathlib import Path
import platform
import re
from statistics import median, quantiles
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
BOLT = ROOT / 'bin/llvm-bolt'
CASES = dict(pair64=1, wrap32=1, triple64=2, edge8=1, hash_staged=1,
             live_of=0, wide64=0, live_dst=0, mixed=0, gap=0, source=0, hash_gcc=0)
BRANCHES = dict(guards=8, copy_taken=1, zero_test=1, live_flags=0, negative=1,
                conflict=0, partial=0, alias64=0)
ENABLED = ['--x86-fold-imul', '--inter-bb-const-prop']
FLAGS = ['--lite=0', '--no-threads', '--bolt-info=0', '--peepholes=none']


def run(*args):
    proc = subprocess.run([str(a) for a in args], text=True, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT)
    if proc.returncode:
        raise RuntimeError(f'{args}: exit {proc.returncode}\n{proc.stdout}')
    return proc.stdout.strip()


def check(condition, message):
    if not condition:
        raise RuntimeError(message)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def validate(name, tmp, out):
    source = ROOT / 'workloads' / name
    expected = run(source)
    check(expected.startswith('PASS 100011 '), name)
    paths = [tmp / (name + suffix) for suffix in ('.off', '.on')]
    counts = []
    branches = name in BRANCHES
    removed = BRANCHES[name] if branches else CASES[name]
    expected_cmp = BRANCHES.get(name, 0)
    proven = 1 if name == 'live_flags' else expected_cmp
    pattern = r'\bj(?!mp)\w+\b' if branches else r'\bimul\b'
    for enabled, path in enumerate(paths):
        options = ENABLED if enabled else []
        log = run(BOLT, source, '-o', path, *FLAGS, *options)
        (out / (path.name + '.log')).write_text(log + '\n')
        matches = re.findall(r'x86-fold-imul: (\d+) instructions removed', log)
        check(matches == ([str(CASES.get(name, 0))] if enabled else []), log)
        if enabled:
            bc = BRANCHES.get(name, 0)
            check(f'{proven} proven, {bc} branches removed, {expected_cmp} comparisons removed' in log, log)
        check(run(path) == expected, f'{path}: checksum mismatch')
        asm = run('objdump', '-d', '--disassemble=kernel', path)
        check('<kernel>:' in asm, asm)
        (out / (path.name + '.asm')).write_text(asm + '\n')
        counts.append(len(re.findall(pattern, asm)))
    check(counts[0] - counts[1] == removed, f'{name}: {counts}')
    hashes = list(map(sha, paths))
    check((hashes[0] == hashes[1]) == (removed == 0), f'{name}: ELF comparison')
    if branches:
        probe = tmp / (name + '.analysis')
        log = run(BOLT, source, '-o', probe, *FLAGS, '--inter-bb-const-prop',
                  '--redundant-branch-elimination=0')
        (out / (name + '.analysis.log')).write_text(log + '\n')
        check(f'{proven} proven, 0 branches removed, 0 comparisons removed' in log, log)
        check(sha(probe) == hashes[0], f'{name}: analysis changed ELF')
    return paths, [name, expected, *counts, 'jcc' if branches else 'imul',
                   expected_cmp, sha(source), *hashes]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--rounds', type=int, default=16)
    parser.add_argument('--iterations', type=int, default=30000000)
    parser.add_argument('--out', type=Path, default=Path('results'))
    parser.add_argument('--cpu', type=int, default=min(os.sched_getaffinity(0)))
    args = parser.parse_args()
    check(args.rounds >= 2 and args.iterations > 0, 'need >=2 rounds and >0 iterations')
    os.sched_setaffinity(0, {args.cpu})
    out = args.out
    logs = out / 'details'
    logs.mkdir(exist_ok=True, parents=True)
    model = next(line for line in Path('/proc/cpuinfo').read_text().splitlines()
                 if line.startswith('model name'))
    (out / 'environment.txt').write_text(
        f'{model}\n{platform.uname()}\n{args}\n{FLAGS}\n{ENABLED}\n{sha(BOLT)}\n' +
        run(BOLT, '--version') + '\n')
    with tempfile.TemporaryDirectory() as d, (out / 'checks.csv').open('w') as c, \
            (out / 'raw.csv').open('w') as f, (out / 'summary.csv').open('w') as s:
        checks, raw, summary = map(csv.writer, (c, f, s))
        checks.writerow('name digest off_count on_count metric cmp_removed input_sha off_sha on_sha'.split())
        raw.writerow('name round first off_cpu_ns on_cpu_ns off_wall_ns on_wall_ns digest'.split())
        summary.writerow('name removed off_cpu_ms on_cpu_ms speedup q1 q3 wall_speedup'.split())
        cases = {}
        for name in CASES | BRANCHES:
            cases[name], row = validate(name, Path(d), logs)
            checks.writerow(row)
            print(name, row[1], row[2:4], flush=True)
        c.flush()
        for name, paths in cases.items():
            times = []
            for i in range(-2, args.rounds):
                order = [0, 1] if i % 2 == 0 else [1, 0]
                values = {}
                for j in order:
                    cpu, wall, digest = run(paths[j], args.iterations).split()
                    values[j] = int(cpu), int(wall), digest
                a, b = values[0], values[1]
                check(a[2] == b[2], f'{name}: timed result mismatch')
                if i >= 0:
                    sample = (a[0], b[0], a[1], b[1])
                    times.append(sample)
                    raw.writerow([name, i, 'on' if order[0] else 'off', *sample, a[2]])
            f.flush()
            ratios = [a / b for a, b, _, _ in times]
            q1, mid, q3 = quantiles(ratios, method='inclusive')
            row = [name, (CASES | BRANCHES)[name], *(round(median(col) / 1e6, 4)
                                       for col in list(zip(*times))[:2]),
                   *(round(v, 4) for v in (mid, q1, q3, median(x / y for _, _, x, y in times)))]
            summary.writerow(row)
            print(*row, flush=True)


if __name__ == '__main__':
    main()
