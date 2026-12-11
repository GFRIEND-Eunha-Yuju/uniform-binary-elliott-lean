#!/usr/bin/env python3
"""Materialize the Elliott modules from their pinned Git objects."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
manifest = json.loads((ROOT / 'sources.json').read_text())
upstream = manifest['revisions']['elliott']
modules = [entry for entry in manifest['modules'].values() if entry['source'] == 'elliott']
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--upstream-checkout', type=Path, help='use an existing Git clone with the pinned commit')
args = parser.parse_args()


def materialize(repo, entry):
    path = ROOT / 'lean' / entry['path']
    blob = subprocess.check_output(['git', '-C', str(repo), 'rev-parse', upstream['revision'] + ':' + entry['git_path']], text=True).strip()
    if blob != entry['git_blob']:
        raise SystemExit(f'Git blob mismatch for {path.name}')
    data = subprocess.check_output(['git', '-C', str(repo), 'cat-file', 'blob', blob])
    if hashlib.sha256(data).hexdigest() != entry['sha256']:
        raise SystemExit(f'SHA-256 mismatch for {path.name}')
    if path.exists():
        if path.read_bytes() != data:
            raise SystemExit(f'Existing file differs from the pin: {path}')
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        tmp.write(data)
    Path(tmp.name).replace(path)


with tempfile.TemporaryDirectory() as tmpdir:
    repo = args.upstream_checkout or Path(tmpdir)
    if not args.upstream_checkout:
        subprocess.run(['git', 'init', '--quiet', '--bare', str(repo)], check=True)
        subprocess.run(['git', '-C', str(repo), 'fetch', '--quiet', '--depth=1', upstream['repository'], upstream['revision']], check=True)
    for entry in modules:
        materialize(repo, entry)
print(f'Verified {len(modules)} Elliott source modules at {upstream["revision"]}.')
