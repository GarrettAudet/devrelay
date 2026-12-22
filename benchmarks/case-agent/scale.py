"""Controlled workload. CLI: python -B scale.py <snapshot> r1|r2"""
import sys, sqlite3, statistics, time, json, tempfile
from pathlib import Path
sys.path.insert(0,str(Path(sys.argv[1]).resolve()))
import learner
if sys.argv[2]=='r2':from planner import plan
def measure(db,fn):
    result=fn()
    ops=0
    def step():
        nonlocal ops
        ops+=100
        return 0
    db.set_progress_handler(step,100)
    assert fn()==result
    db.set_progress_handler(None,0)
    samples=[]
    for i in range(51):
        t=time.perf_counter_ns()
        actual=fn()
        samples.append((time.perf_counter_ns()-t)/1e6)
        assert actual==result
    return dict(median_ms=round(statistics.median(samples),4),p95_ms=round(sorted(samples)[48],4),approx_vm_steps=ops)
def batch(db,who,n):
    with db:
        for i in range(n):
            sid=f'f{i:05d}'
            assert learner.record(db,dict(learner=who,id=sid,day=i,revision=1,family=sid,skill='Math',passed=False,status='rated',assisted=False))
def profile(own,others):
    with tempfile.TemporaryDirectory() as td:
        db=sqlite3.connect(Path(td)/'coach.db')
        try:
            learner.setup(db)
            for i in range(others//1000):batch(db,'other'+str(i),1000)
            batch(db,'focus',own)
            def history():return learner.history(db,'focus')
            assert len(history())==own
            m=dict(own=own,others=others,history=measure(db,history))
            if sys.argv[2]=='r2':
                choices=[dict(case=str(i),family=f'f{i:05d}',skills=['Math'],tier=2,verified=True,unfinished=False,minutes=10) for i in range(1,1001)]
                def decide():return plan(db,'focus',choices,12,1001)
                assert decide()['case']==('100' if own==100 else '1000'),decide()
                m['planner']=measure(db,decide)
            sql=[]
            db.set_trace_callback(sql.append)
            history()
            db.set_trace_callback(None)
            m['queries']=len(sql)
            m['access']=[row[-1] for q in sql[:3] if q.lstrip().lower().startswith(('select','with')) for row in db.execute('explain query plan '+q)]
            return m
        finally:db.close()
print(json.dumps([profile(n,m) for m in (0,19000) for n in (100,1000)],indent=2))
