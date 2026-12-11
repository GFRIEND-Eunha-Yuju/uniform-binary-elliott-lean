#!/usr/bin/env python3
"""Check the release sources and dependency revisions, then rebuild the theorem."""
import argparse, hashlib, json, os, pathlib, re, shutil, subprocess, sys

root = pathlib.Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--packages', type=pathlib.Path, default=root/'.lake/packages', help='directory holding the pinned Lake dependency checkouts and their compiled objects')
parser.add_argument('--lean', default='lean', help='Lean 4.36.0 executable')
parser.add_argument('--jobs', type=int, default=8)
parser.add_argument('--output', type=pathlib.Path, default=root/'verification', help='empty or new output directory')
args = parser.parse_args()
if args.jobs < 1: parser.error('jobs must be positive')
output = args.output.resolve()
if output.exists() and any(output.iterdir()): parser.error('choose an empty output directory')
output.mkdir(parents=True, exist_ok=True)
lean = shutil.which(args.lean)
if not lean: parser.error('Lean executable unavailable')
version = subprocess.check_output([lean, '--version'], cwd=root, text=True).strip()
if not re.search(r'\b4\.36\.0\b',version): parser.error('expected Lean 4.36.0, found '+version)
packages = json.loads((root/'lake-manifest.json').read_text())['packages']
paths = []
revisions = {}
for entry in packages:
    name, revision = entry['name'],entry['rev']
    repo = args.packages.resolve()/name
    head = subprocess.check_output(['git','-C',str(repo),'rev-parse','HEAD'], text=True).strip()
    if head != revision: parser.error('dependency revision mismatch for '+name)
    revisions[name]=head
    lib = repo/'.lake/build/lib/lean'
    if lib.is_dir(): paths.append(str(lib))
if not any((pathlib.Path(p)/'Mathlib.olean').is_file() for p in paths): parser.error('mathlib cache is missing. Run lake exe cache get')
modules = json.loads((root/'sources.json').read_text())['modules']
actual_files = {p.relative_to(root/'lean').as_posix() for p in (root/'lean').rglob('*.lean')}
if actual_files != {m['path'] for m in modules.values()}: parser.error('unexpected or missing source modules')
for info in modules.values():
    if hashlib.sha256((root/'lean'/info['path']).read_bytes()).hexdigest()!=info['sha256']:
        parser.error('source checksum mismatch for '+info['path'])
(output/'environment.json').write_text(json.dumps({'lean':version,'packages':revisions,'source_count':len(modules)},indent=2)+'\n')
env = dict(os.environ, LEAN_PATH=os.pathsep.join(paths), ELLIOTT_LEAN=lean)
command = [sys.executable,str(root/'scripts/verify_modules.py'),'--src',str(root/'lean'),'--olean',str(output/'lib'),'--logs',str(output/'logs'),'--jobs',str(args.jobs),'ElliottAudit.Full']
subprocess.run(command,cwd=root,env=env,check=True)
result=json.loads((output/'logs/result.json').read_text())
if set(result['built'])!=set(modules) or result['failed'] or result['blocked']: raise SystemExit('incomplete source closure')
text = (output/'logs/ElliottAudit.Full.log').read_text()
axioms = re.search(r"'ElliottAudit\.binary_elliott_full' depends on axioms:\s*\[([^\]]+)\]", text)
if not axioms or {a.strip() for a in axioms[1].split(',')} != {'propext','Classical.choice','Quot.sound'}:
    raise SystemExit('unexpected or missing axiom report')
print('PASS', len(result['built']), 'modules. The full declaration uses only propext, Classical.choice and Quot.sound.')
