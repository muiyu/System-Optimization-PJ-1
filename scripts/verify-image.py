#!/usr/bin/python3
"""Verify the archive made by package.py, then smoke-test the extracted files."""
import hashlib
import io
import json
import os
from pathlib import Path
import subprocess
import tarfile
import tempfile

with tarfile.open('bolt-opt.tar.gz') as image, tempfile.TemporaryDirectory() as tmp:
    def read(name):
        return image.extractfile(name).read()

    def blob(item):
        data = read('blobs/sha256/' + item['digest'][7:])
        assert hashlib.sha256(data).hexdigest() == item['digest'][7:]
        assert len(data) == item['size']
        return data

    docker = json.loads(read('manifest.json'))[0]
    manifest = json.loads(blob(json.loads(read('index.json'))['manifests'][0]))
    config = json.loads(blob(manifest['config']))
    layer = blob(manifest['layers'][0])
    assert docker['RepoTags'] == ['bolt-opt:2.0']
    assert json.loads(read(docker['Config'])) == config
    assert read(docker['Layers'][0]) == layer
    assert config['rootfs']['diff_ids'] == ['sha256:' + hashlib.sha256(layer).hexdigest()]
    root = Path(tmp)
    with tarfile.open(fileobj=io.BytesIO(layer)) as fs:
        for m in fs:
            assert not Path(m.name).is_absolute() and '..' not in Path(m.name).parts
            assert m.isfile() or m.isdir()
        fs.extractall(root)
    lib = str(root / 'lib/x86_64-linux-gnu') + ':' + str(root / 'usr/lib/x86_64-linux-gnu')
    env = dict(PATH=str(root / 'usr/bin'), LD_LIBRARY_PATH=lib, PYTHONHOME=str(root / 'usr'),
               PYTHONDONTWRITEBYTECODE='1', LANG='C.UTF-8')
    app = root / 'app'
    loader = root / 'lib64/ld-linux-x86-64.so.2'
    for exe in [root / 'usr/bin/python3', root / 'usr/bin/objdump', app / 'bin/llvm-bolt',
                *list((app / 'workloads').iterdir()), *list((root / 'usr/lib/python3.10/lib-dynload').glob('*.so'))]:
        deps = subprocess.check_output([loader, '--inhibit-cache', '--list', exe],
                                       env=env, text=True)
        for line in deps.splitlines():
            if ' => /' in line:
                assert tmp in line, line
    entry = [root / arg.lstrip('/') for arg in config['config']['Entrypoint']]
    subprocess.run([*entry, '--iterations', '10000', '--rounds', '2'], env=env, cwd=app, check=True)
    print('PASS archive digests, dependencies, extracted workload smoke test')
