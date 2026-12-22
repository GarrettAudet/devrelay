"""Check the grader against a small independent, deliberately slow control and faulty variants."""
import json,sys,subprocess,tempfile
from pathlib import Path
control="""
import json
def setup(db):
    db.execute('create table if not exists control(usr text, key text, body text, primary key(usr,key))')
def record(db,event):
    keys=set("learner id family skill day revision status assisted passed".split())
    if set(event)!=keys:raise ValueError
    for k,x in event.items():
        if k in ['day','revision']:
            if type(x)!=int or not int(k=='revision')<=x<=1000000:raise ValueError
        elif k in ['passed','assisted']:
            if type(x)!=bool:raise ValueError
        elif type(x)!=str or not x:raise ValueError
    if event['status'] not in ['rated','pending','disputed','incident']:raise ValueError
    index=event['learner'],event['id']
    row=db.execute('select body from control where usr=? and key=?',index).fetchone()
    if row:
        other=json.loads(row[0])
        if other['revision']==event['revision'] and other!=event:raise ValueError
        if other['revision']>=event['revision']:return False
    db.execute('replace into control values(?,?,?)',(*index,json.dumps(event)))
    return True
def history(db,learner):
    selected=[]
    rows=[json.loads(row[0]) for row in db.execute('select body from control where usr=?',(learner,))]
    for e in sorted(rows,key=lambda r:(r['day'],r['id'])):
        if e['assisted'] or e['status']!='rated':continue
        if not any((x['family'],x['skill'])==(e['family'],e['skill']) for x in selected):selected.append(e)
    return selected
"""
policy="""
from learner import history
def plan(db,learner,choices,minutes,today):
    rows=[e for e in history(db,learner) if e['day']<=today]
    gaps=[]
    for name in set(x['skill'] for x in rows):
        w=[e for e in rows if e['skill']==name][-3:]
        misses=[e for e in w if not e['passed']]
        if misses and not all(x['passed'] for x in w[-2:]):gaps.append((-len(misses),-misses[-1]['day'],name,[e['id'] for e in misses]))
    _,last,skill,evidence=min(gaps,default=(0,0,'Structure',[]))
    ok=[(-c['tier'],-c['minutes'],c['case']) for c in choices if skill in c['skills'] and c['minutes']+2<=minutes and c['verified'] and not c['unfinished'] and c['family'] not in [e['family'] for e in rows]]
    return dict(skill=skill,evidence=evidence,case=min(ok)[2] if ok else None,minutes=minutes,retest=3-last if evidence else None,why=skill+' practice')
"""
for label,a,b in [('clean',control,policy),('assisted',control.replace("e['assisted'] or ",""),policy),('fit',control,policy.replace("+2<=","+1<=")),('early',control,policy.replace("w[-2:]","w[-1:]"))]:
    with tempfile.TemporaryDirectory() as folder:
        for name,src in [('learner',a),('planner',b)]:Path(folder,name+'.py').write_text(src)
        check=json.loads(subprocess.check_output([sys.executable,'-B','checks.py',folder,'r2']))
        failed=[k for k,v in check.items() if v!='pass']
        print(label,len(check),failed)
        assert bool(failed)==(label!='clean'),check
