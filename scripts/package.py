#!/usr/bin/python3
"""Build a single-layer linux/amd64 image from Ubuntu 22.04 runtime files."""
from pathlib import Path
import hashlib
import json
import os
import re
import shutil
import subprocess
import tarfile
import tempfile

from run import BRANCHES, CASES

base = Path(__file__).resolve().parents[1]
os.chdir(base)
tag = 'bolt-opt:2.0'
env = ['PATH=/app/bin:/usr/bin:/bin', 'PYTHONDONTWRITEBYTECODE=1', 'LANG=C.UTF-8']


def copy(src, dst):
    target = fs / dst.lstrip('/')
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(src, target)
    target.chmod(0o755 if os.access(src, os.X_OK) else 0o644)


def runtime(path, dst):
    copy(path, dst)
    output = subprocess.check_output(['ldd', str(path)], text=True, env={'PATH': '/usr/bin:/bin'})
    for dep in re.findall(r'(/(?:lib64|lib|usr/lib)/[^ ]+) \(', output):
        copy(dep, dep)


def canonical(info):
    info.uid = info.gid = info.mtime = 0
    info.uname = info.gname = ''
    return info


def blob(data, kind):
    if isinstance(data, dict):
        data = json.dumps(data, separators=(',', ':')).encode()
    digest = hashlib.sha256(data).hexdigest()
    (blobs / digest).write_bytes(data)
    return {'mediaType': 'application/vnd.oci.image.' + kind,
            'digest': 'sha256:' + digest, 'size': len(data)}


def filename(desc):
    return 'blobs/sha256/' + desc['digest'][7:]


with tempfile.TemporaryDirectory() as tmp:
    fs = Path(tmp) / 'fs'
    image = Path(tmp) / 'image'
    blobs = image / 'blobs/sha256'
    blobs.mkdir(parents=True)
    for path in ('/usr/bin/python3', '/usr/bin/objdump', '/bin/sh'):
        runtime(path, path)
    runtime('bin/llvm-bolt', '/app/bin/llvm-bolt')
    for name in CASES | BRANCHES:
        src = Path('workloads') / name
        runtime(src, '/app/' + str(src))
    copy('bin/LLVM-LICENSE.txt', '/app/LLVM-LICENSE.txt')
    for src in (Path('scripts/run.py'), *Path('bench').iterdir()):
        copy(src, '/app/' + str(src))
    stdlib = Path('/usr/lib/python3.10')
    packages = {'collections', 'concurrent', 'ctypes', 'email', 'encodings', 'html',
                'http', 'importlib', 'json', 'lib-dynload', 'logging', 'multiprocessing',
                're', 'urllib', 'xml'}
    for src in stdlib.rglob('*'):
        if src.parent != stdlib and src.relative_to(stdlib).parts[0] not in packages:
            continue
        if src.is_file() and not src.is_symlink() and src.suffix == '.py':
            copy(src, str(src))
        elif src.suffix == '.so' and src.name.split('.')[0] in (
                '_hashlib', '_sha256', '_statistics', '_random', '_bisect', '_decimal',
                '_csv', 'math', '_posixsubprocess', 'select', 'fcntl', '_struct',
                '_bz2', '_lzma', 'binascii', '_sha512', '_json'):
            runtime(src, str(src))
    for pkg in ('libc6 libstdc++6 libgcc-s1 python3.10-minimal libpython3.10-stdlib '
                'binutils binutils-common libbinutils libctf0 zlib1g libexpat1 '
                'libssl3 libbz2-1.0 liblzma5 dash').split():
        src = Path('/usr/share/doc') / pkg / 'copyright'
        if src.exists():
            copy(src, str(src))
    shutil.copytree('/usr/share/common-licenses', fs / 'usr/share/common-licenses')
    (fs / 'tmp').mkdir()
    (fs / 'tmp').chmod(0o1777)
    (fs / 'app/results').mkdir()
    (fs / 'app/results').chmod(0o777)
    layerfile = Path(tmp) / 'layer.tar'
    with tarfile.open(layerfile, 'w') as archive:
        for path in sorted(fs.iterdir()):
            archive.add(path, arcname=path.name, filter=canonical)
    layer = blob(layerfile.read_bytes(), 'layer.v1.tar')
    config = blob({'architecture': 'amd64', 'os': 'linux',
                   'config': {'WorkingDir': '/app', 'Env': env,
                              'Entrypoint': ['/usr/bin/python3', '/app/scripts/run.py']},
                   'history': [{'created_by': 'scripts/package.py'}],
                   'rootfs': {'type': 'layers', 'diff_ids': [layer['digest']]}}, 'config.v1+json')
    manifest = blob({'schemaVersion': 2, 'mediaType': 'application/vnd.oci.image.manifest.v1+json',
                     'config': config, 'layers': [layer]}, 'manifest.v1+json')
    manifest['annotations'] = {'org.opencontainers.image.ref.name': tag,
                               'io.containerd.image.name': 'docker.io/library/' + tag}
    (image / 'index.json').write_text(json.dumps({'schemaVersion': 2, 'manifests': [manifest]}))
    (image / 'oci-layout').write_text('{"imageLayoutVersion":"1.0.0"}')
    (image / 'manifest.json').write_text(json.dumps([{'Config': filename(config),
                                                       'RepoTags': [tag], 'Layers': [filename(layer)]}]))
    with tarfile.open('bolt-opt.tar.gz', 'w:gz', compresslevel=4) as archive:
        for path in sorted(image.iterdir()):
            archive.add(path, arcname=path.name, filter=canonical)
