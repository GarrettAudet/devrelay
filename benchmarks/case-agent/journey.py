"""Replay one learner's evidence, challenge a false grade, restart, then check the next intervention."""
import sys, json, sqlite3,tempfile
from pathlib import Path
root=Path(__file__).parent
arm,r=sys.argv[1:]
sys.path.insert(0,str(root/'apps'/arm/r))
from learner import setup,record,history
if r=='r2':from planner import plan
def open_db():
    db=sqlite3.connect(path)
    setup(db)
    return db
def answer(id,day,**kw):
    return dict(learner='Case',id=id,family=id,skill='Math',day=day,revision=1,status='rated',assisted=False,passed=False)|kw
def review(db):
    return plan(db,'Case',[dict(case=name,family=name,skills=[s],minutes=10,tier=t,verified=True,unfinished=False) for name,s,t in [('Cedar','Structure',3),('Birch','Math',2)]],12,6)
with tempfile.TemporaryDirectory() as td:
    path=Path(td)/'practice.db'
    db=open_db()
    a=answer('air',3)
    b=answer('food',4,assisted=True,passed=True)
    c=answer('bank',5,passed=True)
    for x in [a,b,c]:assert record(db,x)
    assert record(db,a) is False
    db.commit()
    db.close()
    db=open_db()
    assert history(db,'Case')==[a,c]
    results=[dict(journey='Resume a partial answer and a later independent pass. Ignore assisted retry and replay.',success=True,failureHandled=True)]
    if r=='r2':
        old=review(db)
        assert (old['case'],old['retest'],old['evidence'])==('Birch',6,['air'])
    assert record(db,a|dict(revision=2,status='disputed'))
    assert not record(db,a)
    db.commit()
    db.close()
    db=open_db()
    assert history(db,'Case')==[c]
    if r=='r2':
        new=review(db)
        assert (new['case'],new['retest'],new['evidence'])==('Cedar',None,[])
        results.append(dict(journey='A 12-minute Math session becomes a Structure diagnostic after dispute and reopen',success=True,failureHandled=True,before=old,after=new))
    results.append(dict(journey='Dispute the grade and prevent an old replay from restoring it after restart.',success=True,failureHandled=True))
    db.close()
(root/'results'/arm/r/'journey.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
print(results)
