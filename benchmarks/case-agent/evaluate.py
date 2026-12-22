"""Replay isolated candidate tests, hidden checks and scale. No credentials or network required."""
import json,sys,hashlib,subprocess,os,ast,statistics
from pathlib import Path
base=Path(__file__).resolve().parent
def hashfile(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def run(path,*args):
    p=subprocess.run([sys.executable,'-B',*args],cwd=path,capture_output=True,text=True,timeout=120,env={**os.environ,'PYTHONUTF8':'1'})
    if p.returncode:print('Failed',args,p.stderr[-900:])
    return p.stdout if not p.returncode else None,p.stdout+p.stderr
def assess(arm,r,scale=False):
    app=base/'apps'/arm/r
    evidence=base/'results'/arm/r
    evidence.mkdir(exist_ok=True,parents=True)
    def save(name,d): (evidence/name).write_text(d,encoding='utf-8')
    manifest={p.name:hashfile(p) for p in app.iterdir() if p.is_file()}
    if r=='r2':
        prev=base/'apps'/arm/'r1'
    else:prev=base/'seed'
    changed=[p.name for p in prev.iterdir() if p.is_file() and p.name!='README.md' and manifest.get(p.name)!=hashfile(p)]
    info={}
    for p in app.glob('*.py'):
        src=p.read_text(encoding='utf-8-sig')
        tree=ast.parse(src)
        funcs=[(f.name,f.end_lineno-f.lineno+1) for f in ast.walk(tree) if isinstance(f,ast.FunctionDef)]
        info[p.name]=dict(lines=len(src.splitlines()),functions=len(funcs),longest=max(funcs,key=lambda f:f[1],default=None))
    save("snapshot.json",json.dumps(dict(hashes=manifest,modified_prior_files=changed,code=info),indent=2))
    if scale:
        a,b=run(base,'scale.py',str(app),r)
        if a:save('scale.json',a)
        else:save('scale-failure.log',b)
        return
    passed,native=run(app,'-m','unittest','discover','-v')
    save("native.txt",native)
    a,b=run(base,'checks.py',str(app),r)
    save('hidden.json' if a else 'failure.log',b)
    hidden=json.loads(a) if a else {'harness':'error'}
    print(arm,r,'changed',changed,'native',native.splitlines()[-3:],'hidden',len(hidden),'failures',{k:v for k,v in hidden.items() if v!='pass'})
    assert manifest=={p.name:hashfile(p) for p in app.iterdir() if p.is_file()}
if __name__=='__main__':
    if len(sys.argv)>1:assess(*sys.argv[1:])
    else:
        for r in ['r1','r2']:
            for arm in ['devrelay','harness2']:
                assess(arm,r)
                assess(arm,r,True)
