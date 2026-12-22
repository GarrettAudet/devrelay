"""Exploratory regression sensitivity, not observed product bugs.
Run each final suite against identical API-level fault injections in isolation.
Only modify in-memory functions. Keep candidate files unchanged.
"""
import io, sys, unittest, json, subprocess
from pathlib import Path
def inject(name):
    import learner
    record,history=learner.record,learner.history
    def broken(db,event):
        if name=='accept_extra_fields' and isinstance(event,dict):
            expected='learner id family skill day revision status assisted passed'.split()
            event={k:v for k,v in event.items() if k in expected}
        if name=='bool_day' and type(event.get('day'))==bool:
            event=event|dict(day=int(event['day']))
        if name=='count_assisted' and event.get('assisted') is True:
            event=event|dict(assisted=False)
        if name=='ignore_disputes' and event.get('status')=='disputed':
            return True
        if name=='discard_incidents' and event.get('status')=='incident':
            return True
        result=record(db,event)
        if name=='auto_commit':db.commit()
        if name=='replay_writes':return True
        if name=='alter_input' and result is False:event['revision']=0
        return result
    def wrong_history(db,learner):
        rows=history(db,learner)
        if name=='integer_passed':return [x|dict(passed=int(x['passed'])) for x in rows]
        if name=='reverse_ties':
            result=[]
            for day in sorted(set(r['day'] for r in rows)):
                result.extend(reversed([r for r in rows if r['day']==day]))
            return result
        return rows
    learner.record=broken
    learner.history=wrong_history
    import planner
    plan=planner.plan
    def wrong_plan(db,learner,choices,minutes,today):
        copied=list(choices)
        if name=='ignore_verification':copied=[c|dict(verified=True) for c in copied]
        if name=='allow_incomplete':copied=[c|dict(unfinished=False) for c in copied]
        if name=='reuse_family':copied=[c|dict(family='new-never-seen') for c in copied]
        if name=='future_leak':today=1000000
        if name=='rank_first':copied=[c|dict(skills=list(c['skills'])+['Math','Structure']) for c in copied]
        if name=='tier_blind':copied=[c|dict(tier=1) for c in copied]
        if name=='overrun':copied=[c|dict(minutes=max(1,c['minutes']-1)) for c in copied]
        r=plan(db,learner,copied,minutes,today)
        if name=='reversed_evidence':r['evidence'].reverse()
        if name=='late_retest' and r['retest'] is not None:r['retest']+=1
        if name=='empty_rationale':r['why']=''
        return r
    planner.plan=wrong_plan
faults=['accept_extra_fields','bool_day','count_assisted','ignore_disputes','discard_incidents','auto_commit','replay_writes','alter_input','integer_passed','reverse_ties','ignore_verification','allow_incomplete','reuse_family','future_leak','rank_first','tier_blind','overrun','reversed_evidence','late_retest','empty_rationale']
if len(sys.argv)>2:
    sys.path.insert(0,str(Path.cwd()))
    inject(sys.argv[2])
    suite=unittest.defaultTestLoader.discover('.')
    result=unittest.TextTestRunner(stream=io.StringIO()).run(suite)
    assert result.testsRun>0
    print(json.dumps([str(t).split(' ')[0] for t,_ in result.failures+result.errors]))
else:
    root=Path(__file__).resolve().parent
    arm=sys.argv[1]
    caught={}
    for name in ['clean']+faults:
        caught[name]=json.loads(subprocess.check_output([sys.executable,'-B',str(Path(__file__).resolve()),arm,name],cwd=root/'apps'/arm/'r2',timeout=30))
    assert not caught['clean']
    print(arm,sum(map(bool,caught.values())),'of',len(faults),'missed',[k for k in faults if not caught[k]])
    (root/'results'/arm/'r2'/'sensitivity.json').write_text(json.dumps(caught,indent=2))
