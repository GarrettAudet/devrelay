"""Independent black-box checks for a supplied release folder, without provider calls."""
import sys, json, sqlite3, tempfile, copy, random
from pathlib import Path
sys.path.insert(0,str(Path(sys.argv[1]).resolve()))
import learner as l
if sys.argv[2]=='r2':
    from planner import plan
out={}
def e(id='a',day=1,skill='Math',**kw):
    return dict(id=id,learner='L',family=id,day=day,revision=1,skill=skill,passed=False,status='rated',assisted=False)|kw
def check(name, fn):
    with tempfile.TemporaryDirectory() as td:
        path=Path(td)/'data.db'
        db=sqlite3.connect(path)
        try:
            l.setup(db)
            fn(db,path)
            out[name]='pass'
        except Exception as ex:out[name]=repr(ex)
        finally:db.close()
def bad(db,x):
    try:l.record(db,x)
    except ValueError:return
    raise AssertionError(x)
def replay(db,p):
    a=e()
    b=e(revision=3,day=2)
    for r,expected in [(a,True),(a,False),(b,True),(e(revision=2),False)]:
        assert l.record(db,r) is expected
    bad(db,b|{'family':'Z'})
    assert l.history(db,'L')==[b]
    db.commit()
    con=sqlite3.connect(p)
    try:
        l.setup(con)
        assert l.history(con,'L')==[b]
        assert l.record(con,b) is False
    finally:con.close()
def tx(db,p):
    db.execute('CREATE TABLE attempts(id)')
    db.execute('INSERT INTO attempts VALUES (7)')
    l.setup(db)
    l.record(db,e())
    l.history(db,'L')
    db.rollback()
    assert db.execute('SELECT * FROM attempts').fetchall()==[]
    assert l.history(db,'L')==[]
def validate(db,p):
    for k in e():
        for v in [None,[],{},3.1,b'a']:
            bad(db,e()|{k:v})
        bad(db,{n:v for n,v in e().items() if n!=k})
    for k in ['id','learner','family','skill']:
        bad(db,e()|{k:''})
    for k in ['day','revision']:
        for v in [-1,True,1000001,'3']:
            bad(db,e()|{k:v})
    for k in ['assisted','passed']:
        for v in [0,1,'true']:bad(db,e()|{k:v})
    for a in [e(revision=0),e(extra=1),e(status='RATED')]:bad(db,a)
    assert not l.history(db,'L')
    assert l.record(db,e(day=0))
    bad(db,e(day=False))
    assert l.record(db,e(day=1000000,revision=1000000))
def tenant(db,p):
    for a in ['L','l',' L','零',' ', 'x\0y']:
        x=e(learner=a,skill=a)
        l.record(db,x)
    for a in ['L','l',' L','零',' ', 'x\0y']:
        assert l.history(db,a)==[e(learner=a,skill=a)]
    assert not l.history(db,'nobody')
def corrections(db,p):
    a=e('1',family='f')
    b=e('2',family='f')
    for r in [b,a]:l.record(db,r)
    assert l.history(db,'L')==[a]
    for status in ['disputed','pending','incident','rated']:
        v=['disputed','pending','incident','rated'].index(status)+2
        l.record(db,a|dict(status=status,revision=v,assisted=status=='rated'))
        assert l.history(db,'L')==[b]
    c=a|dict(skill='New',revision=6,day=0)
    l.record(db,c)
    assert l.history(db,'L')==[c,b]
def stream(db,p):
    rand=random.Random(1830)
    rows=[e(str(i),rand.randrange(20),rand.choice(['A','B']),family=str(rand.randrange(30)),revision=r,assisted=i%13==0,passed=i%2==0,status=rand.choice(['rated','rated','pending'])) for i in range(200) for r in range(1,4)]
    rand.shuffle(rows)
    current={}
    for x in rows:
        before=x.copy()
        keep=x['revision']>current.get(x['id'],{}).get('revision',0)
        assert l.record(db,x) is keep and x==before
        if keep:current[x['id']]=x
    expect={}
    for x in sorted(current.values(),key=lambda x:(x['day'],x['id'])):
        if not x['assisted'] and x['status']=='rated':expect.setdefault((x['skill'],x['family']),x)
    actual=l.history(db,'L')
    assert actual==list(expect.values()) and all(type(x[k])==bool for x in actual for k in ('passed','assisted'))
for fn in [replay,tx,validate,tenant,corrections,stream]:check(fn.__name__,fn)
def option(case='A',skill='Math',**kw):
    return dict(case=case,skills=[skill],family=case,tier=2,minutes=10,verified=True,unfinished=False,industry='other')|kw
def scenario(name,rows,skill,ids,retest,choices=[],case=None,minutes=12,today=10):
    def probe(db,p):
        for r in rows:l.record(db,r)
        before=copy.deepcopy(choices)
        db.commit()
        db.execute('PRAGMA query_only=1')
        result=plan(db,'L',choices,minutes,today)
        why=result.pop('why')
        assert skill.lower() in why.lower(),why
        assert choices==before
        assert result==dict(skill=skill,evidence=ids,retest=retest,minutes=minutes,case=case),result
    check(name,probe)
if sys.argv[2]=='r2':
    scenario('diagnostic',[],'Structure',[],None,[option('start','Structure')],'start')
    scenario('one minute',[e()],'Math',['a'],4,minutes=1)
    scenario('scope',[e(day=11),e('x',assisted=True),e('b',learner='other'),e('c',status='pending')],'Structure',[],None)
    scenario('12 min',[e(day=4),e('b',6,passed=True)],'Math',['a'],7,[option('premium','Structure',tier=3),option('fit'),option('long',tier=3,minutes=11)],'fit')
    scenario('cleared',[e(),e('b',2,passed=True),e('c',3,passed=True)],'Structure',[],None)
    scenario('frequency',[e(),e('b',2),e('c',9,'Other')],'Math',['a','b'],5)
    scenario('recent',[e(),e('b',2,'Z')],'Z',['b'],5)
    scenario('lexical',[e(),e('x',1,'A')],'A',['x'],4)
    scenario('tie',[e('2'),e('10'),e('3',passed=True),e('9',day=10)],'Math',['2','9'],13)
    scenario('stale family',[e('z',0,'Other',passed=True),e('a'),e('b'),e('c'),e('d')],'Math',['b','c','d'],4,[option('z',tier=3),option('a',tier=3),option('B'),option('A'),option('C',tier=3,verified=False),option('D',tier=3,unfinished=True)],'A')
    scenario('ranking',[e()],'Math',['a'],4,[option('B',tier=3,minutes=3),option('A'),option('Z',tier=3,minutes=9)],'Z')
    scenario('correction',[e(),e(revision=2,status='incident'),e('b',4,'New')],'New',['b'],7,[option('a','New')],'a')
    scenario('maximum',[e(day=1000000)],'Math',['a'],1000003,today=1000000)
print(json.dumps(out,indent=2))
