"""Repeat correctness checks and workloads on disposable copies. No model calls."""
from pathlib import Path
import shutil,sys,subprocess,json,tempfile,hashlib
base=Path(__file__).resolve().parent
with tempfile.TemporaryDirectory() as td:
    root=Path(td)
    for d in ['apps','seed']:shutil.copytree(base/d,root/d)
    for name in ['evaluate','checks','additional','paired','sensitivity','journey','calibrate']:
        shutil.copyfile(base/(name+'.py'),root/(name+'.py'))
    def run(*args):
        subprocess.run([sys.executable,'-B',*args],cwd=root,check=True,timeout=180)
    run('calibrate.py')
    for arm in ['devrelay','harness2']:
        for r in ['r1','r2']:
            dest=Path('results')/arm/r
            files=json.loads((base/dest/'snapshot.json').read_text())['hashes']
            for name,digest in files.items():
                assert hashlib.sha256((root/'apps'/arm/r/name).read_bytes()).hexdigest()==digest
            run('evaluate.py',arm,r)
            assert (root/dest/'native.txt').read_text().strip().endswith('OK')
            checks=json.loads((root/dest/'hidden.json').read_text())
            assert len(checks)==(6 if r=='r1' else 19) and set(checks.values())=={'pass'}
            run('journey.py',arm,r)
        extra=json.loads(subprocess.check_output([sys.executable,'-B','additional.py',str(root/'apps'/arm/'r2')],cwd=root))
        print(arm,extra,flush=True)
        assert extra['failed']==0
        run('sensitivity.py',arm)
        assert json.loads((root/dest/'sensitivity.json').read_text())==json.loads((base/dest/'sensitivity.json').read_text())

    run('paired.py')
    print('Replay complete. Timing varies by machine.')
