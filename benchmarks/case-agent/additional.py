"""Supplementary generated planner tests, separate from the locked grading suite."""
from pathlib import Path
import copy,sys,random,sqlite3,json
sys.path.insert(0,str(Path(sys.argv[1]).resolve()))
from learner import record,setup,history
from planner import plan
rng=random.Random(31078)
skill_names=['Math','Structure','Exhibits','α','A','a']
def oracle(events,options,minutes,today):
    rows=[]
    families=set()
    for e in sorted(events.values(),key=lambda x:(x['day'],x['id'])):
        if e['day']>today or e['assisted'] or e['status']!='rated':continue
        key=e['family'],e['skill']
        if key not in families:
            rows.append(e)
            families.add(key)
    pool=[]
    for skill in sorted(skill_names):
        window=[r for r in rows if r['skill']==skill][-3:]
        errors=[r for r in window if not r['passed']]
        if errors and not all(r['passed'] for r in window[-2:]):
            pool.append((-len(errors),-errors[-1]['day'],skill,[r['id'] for r in errors]))
    _,when,skill,ids=min(pool,default=(0,0,'Structure',[]))
    avail=[]
    for opt in options:
        if opt['verified'] and not opt['unfinished'] and skill in opt['skills'] and opt['minutes']<=minutes-2 and all(e['family']!=opt['family'] for e in rows):
            avail.append((-opt['tier'],-opt['minutes'],opt['case']))
    return dict(skill=skill,evidence=ids,retest=3-when if ids else None,case=min(avail)[-1] if avail else None,minutes=minutes)
failed=[]
for trial in range(1000):
    db=sqlite3.connect(':memory:')
    setup(db)
    events={}
    today=rng.randint(0,20)
    minutes=rng.choice([1,3,5,12,15,60,120])
    for i in range(rng.randrange(65)):
        name=str(rng.randrange(40))
        row=dict(learner='L',id=name,day=rng.randint(0,19),family=str(rng.randrange(18)),passed=rng.random()<0.5,status=rng.choice(['rated']*6+['pending','disputed','incident']),assisted=rng.random()<0.15,skill=rng.choice(skill_names),revision=i+1)
        record(db,row)
        events[name]=row
    opts=[dict(case=f'c{i}',family=str(rng.randrange(26)),minutes=rng.randrange(1,17),skills=rng.sample(skill_names,rng.randrange(7)),tier=rng.randrange(1,4),verified=rng.random()<0.9,unfinished=rng.random()<0.2) for i in range(rng.randrange(30))]
    expected=oracle(events,opts,minutes,today)
    try:
        got=plan(db,'L',copy.deepcopy(opts),minutes,today)
        why=got.pop('why')
        if got!=expected or not why:failed.append((trial,expected,got))
    except Exception as e:failed.append((trial,repr(e)))
    db.close()
print(json.dumps(dict(count=1000,failed=len(failed),examples=failed[:3]),indent=2))
