"""Build only the named project modules, starting with pinned dependency .oleans."""
import argparse, concurrent.futures, hashlib, json, os, pathlib, re, subprocess, sys, time
p = argparse.ArgumentParser()
p.add_argument('--src', type=pathlib.Path, action='append', required=True)
p.add_argument('--olean', type=pathlib.Path, required=True)
p.add_argument('--logs', type=pathlib.Path, required=True)
p.add_argument('--jobs', type=int, default=8)
p.add_argument('roots', nargs='+')
args=p.parse_args()
out=args.olean.resolve(); logs=args.logs.resolve()
out.mkdir(parents=True,exist_ok=True); logs.mkdir(parents=True,exist_ok=True)
roots=[s.resolve() for s in args.src]; local={}; deps={}; paths={}
env=os.environ.copy(); env['LEAN_PATH']=os.pathsep.join([str(out), env['LEAN_PATH']]); lean=env['ELLIOTT_LEAN']
regex=re.compile(r'^\s*(?:(?:public|private|meta|all)\s+)*import\s+([\w.]+)',re.M)
def resolve(m):
    rel=pathlib.Path(*m.split('.')).with_suffix('.lean')
    for root in roots:
        if (root/rel).is_file(): return root,rel
    return None

def visit(m):
    if m in deps:return
    src=resolve(m)
    if src is None:raise ValueError('Module outside project: '+m)
    root,rel=src; local[m]=src; source=(root/rel).read_text(); paths[m]=hashlib.sha256(source.encode()).hexdigest()
    deps[m]={child for child in regex.findall(source) if resolve(child)}
    for child in deps[m]:visit(child)
for m in args.roots:visit(m)
(logs/'manifest.json').write_text(json.dumps(dict(modules=paths, imports={k:sorted(v) for k,v in deps.items()}, roots=args.roots),indent=2))

def build(m):
    root,rel=local[m]; dest=out/rel.with_suffix('.olean');dest.parent.mkdir(parents=True,exist_ok=True)
    with (logs/(m+'.log')).open('w') as f:
        t=time.monotonic(); r=subprocess.run([lean,'-j','2','-o',str(dest),str(rel)],cwd=root,env=env,stdout=f,stderr=subprocess.STDOUT)
    return r.returncode,round(time.monotonic()-t,1)
finished=set(); pending=set(deps); failed=set(); blocked=set(); running={}
with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
    while pending or running:
        for m in sorted(pending):
            if deps[m] & (failed|blocked):blocked.add(m);pending.remove(m);continue
            if len(running)<args.jobs and deps[m]<=finished:
                running[pool.submit(build,m)]=m;pending.remove(m)
        if not running:
            if pending and any(deps[m] & (failed|blocked) for m in pending):continue
            if pending:raise RuntimeError('Cyclic imports: '+repr(pending))
            break
        done,_=concurrent.futures.wait(running,return_when=concurrent.futures.FIRST_COMPLETED)
        for f in done:
            m=running.pop(f);rc,dt=f.result();(failed if rc else finished).add(m);print(rc,dt,m,flush=True)
print('BUILT',len(finished),'FAILED',len(failed),'BLOCKED',len(blocked),flush=True)
(logs/'result.json').write_text(json.dumps(dict(built=sorted(finished), failed=sorted(failed), blocked=sorted(blocked)),indent=2))
sys.exit(int(bool(failed or blocked)))
