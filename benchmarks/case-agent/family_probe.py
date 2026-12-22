"""Post hoc probe motivated by the R2 reflection. Swap family for case title in the freshness check."""
import sys, unittest,io,json
from pathlib import Path
root=Path(__file__).resolve().parent
for arm in ['devrelay','harness2']:
    app=root/'apps'/arm/'r2'
    sys.path.insert(0,str(app))
    for m in ['learner','planner','test_planner']:sys.modules.pop(m,None)
    import planner, learner
    real=planner.plan
    def faulty(db,learner,choices,minutes,today):
        return real(db,learner,[x|dict(family=x['case']) for x in choices],minutes,today)
    import sqlite3
    db=sqlite3.connect(':memory:')
    learner.setup(db)
    learner.record(db,dict(learner='L',id='turn12',family='shared',skill='Math',day=1,revision=1,status='rated',assisted=False,passed=False))
    options=[dict(case=name,family=family,skills=['Math'],minutes=10,tier=t,verified=True,unfinished=False) for name,family,t in [('Rename','shared',3),('Fresh','new',1)]]
    assert real(db,'L',options,12,2)['case']=='Fresh'
    assert faulty(db,'L',options,12,2)['case']=='Rename'
    db.close()
    planner.plan=faulty
    import test_planner
    suite=unittest.defaultTestLoader.loadTestsFromModule(test_planner)
    result=unittest.TextTestRunner(stream=io.StringIO()).run(suite)
    assert not result.errors and result.testsRun
    out=dict(detected=bool(result.failures),failures=[t.id() for t,_ in result.failures])
    print(arm,out)
    (root/'results'/arm/'r2'/'family-probe.json').write_text(json.dumps(out,indent=2))
    sys.path.pop(0)
