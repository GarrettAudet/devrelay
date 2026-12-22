"""Alternate workflow order per pair and isolate clocks from setup. Use R2 for both operations."""
import importlib,sys,time,statistics,random,tempfile,tracemalloc,sqlite3,json
from pathlib import Path
root=Path(__file__).resolve().parent
arms=['devrelay','harness2']
def modules(arm):
    sys.path.insert(0,str(root/'apps'/arm/'r2'))
    for name in ('learner','planner'):sys.modules.pop(name,None)
    import learner,planner
    sys.path.pop(0)
    return learner,planner
def setup(db,learner,own,others,distinct):
    learner.setup(db)
    rng=random.Random(8765)
    with db:
        for i in range(own+others):
            learner.record(db,dict(id=str(i),learner='L' if i<own else str(i//1000),family=f'f{i%distinct}',day=rng.randrange(1000),revision=1,assisted=False,passed=False,status='rated',skill='Math'))
def run(own,others,distinct,td):
    data={}
    options=[dict(case=str(i),family='f'+str(i),minutes=10,skills=['Math'],tier=1,verified=True,unfinished=False) for i in range(1,1001)]
    for arm in arms:
        db=sqlite3.connect(Path(td)/(arm+'.sqlite'))
        db.row_factory=sqlite3.Row
        learner,planner=modules(arm)
        setup(db,learner,own,others,distinct)
        data[arm]=dict(history=lambda l=learner,d=db:l.history(d,'L'),planner=lambda p=planner,d=db:p.plan(d,'L',options,12,1002),db=db)
    answer=dict(own=own,others=others,distinct=distinct)
    for op in ['history','planner']:
        def check(value):
            if op=='history':return value
            return {k:v for k,v in value.items() if k!='why'}
        expected=check(data[arms[0]][op]())
        if op=='history':assert len(expected)==distinct
        else:assert expected['case']==min(str(i) for i in range(distinct,1001))
        times={a:[] for a in arms}
        for i in range(110):
            for arm in (arms if i%2==0 else arms[::-1]):
                fn=data[arm][op]
                t=time.perf_counter_ns()
                result=fn()
                ms=(time.perf_counter_ns()-t)/1e6
                assert check(result)==expected
                if i>=10:times[arm].append(ms)
                del result
        answer[op]={}
        for arm in arms:
            durations=times[arm]
            tracemalloc.start()
            data[arm][op]()
            peak=tracemalloc.get_traced_memory()[1]
            tracemalloc.stop()
            answer[op][arm]=dict(median_ms=round(statistics.median(durations),3),p95_ms=round(sorted(durations)[94],3),peak_python_bytes=peak)
    for arm in arms:data[arm]['db'].close()
    return answer
output=[]
for spec in [(100,0,100),(1000,0,1000),(100,19000,100),(1000,19000,1000),(1000,19000,20)]:
    with tempfile.TemporaryDirectory() as t:
        row=run(*spec,t)
        output.append(row)
        print(row,flush=True)
(root/'results'/'paired.json').write_text(json.dumps(output,indent=2))
