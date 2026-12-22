"""Local benchmark port for the upstream Harness² scheduler. No judge data in this adapter."""
import json,os,shutil,subprocess,time,re,sys
from pathlib import Path
from harness2.core import schedule,tree
from harness2.core.proposer import Proposer,Reply,ProposerError
from harness2.core.spec import BenchPrompts,BenchSpec,ChannelSpec
from harness2.substrate.codex import CodexSubstrate

study=Path(__file__).resolve().parent
lab=study.parent
root=lab/'h2'
model='gpt-6.3-astra'
artifacts=['learner.py','test_baseline.py','test_learner.py','README.md','planner.py','test_planner.py']
channel=ChannelSpec('opencode',model,effort='medium') # interface metadata only, overridden below

def read(path):
    return path.read_text(encoding='utf-8')

def save(path,text):
    path.parent.mkdir(exist_ok=True,parents=True)
    path.write_text(text,encoding='utf-8',newline='\n')

def ask(work,prompt,write):
    log=work.parent
    save(log/'request.txt',prompt)
    print('Start',str(log.relative_to(root)),flush=True)
    start=time.monotonic()
    args=[os.environ['BENCH_CODEX'],'-a','never','exec','--ephemeral','--skip-git-repo-check',
          '--sandbox','workspace-write' if write else 'read-only','--model',model,
          '-c','model_reasoning_effort="medium"','-c','web_search="disabled"',
          '--json','--output-last-message',str(log/'answer.txt'),'-']
    result=subprocess.run(args,cwd=work,input=prompt.encode(),capture_output=True,timeout=720)
    seconds=round(time.monotonic()-start,2)
    (log/'stdout.jsonl').write_bytes(result.stdout)
    (log/'stderr.log').write_bytes(result.stderr)
    history=[]
    usage=[]
    for line in result.stdout.splitlines():
        try: event=json.loads(line)
        except ValueError: continue
        if event.get('type')=='turn.completed':usage.append(event.get('usage'))
        if event.get('type')!='item.completed':continue
        item=event['item']
        if item['type']=='agent_message':
            history.append(item['text'])
        elif item['type']=='command_execution':
            history.append('[ACTION] '+item.get('command','')[-450:]+'\n[OBSERVATION] '+item.get('aggregated_output','')[-1200:])
        elif item['type']=='file_change':
            history.append('[EDIT] '+str(item.get('changes',[]))[:360])
    save(log/'timing.json',json.dumps(dict(seconds=seconds,usage=usage,exit=result.returncode)))
    text='\n'.join(history)
    for path in (str(lab),str(Path.home()),str(lab).replace('\\','/'),str(Path.home()).replace('\\','/')):
        text=text.replace(path,'[local]')
    save(log/'trace.txt',text)
    if result.returncode or not (log/'answer.txt').is_file():
        raise ProposerError('Codex session failed, inspect '+str(log),attempts=1)
    print('Done',log.name,seconds,flush=True)
    return read(log/'answer.txt'),seconds

class Editors(Proposer):
    def call(self,mission,context_dir,label,**kwargs):
        name=re.sub('[^a-zA-Z0-9._-]','_',label)
        work=root/'editors'/self.task/name/'work'
        shutil.copytree(context_dir,work/'context')
        edit=bool(kwargs.get('harvest'))
        instruction=('Use Windows PowerShell. Work only with the provided synthetic context. No external access, commits or delegation. '
                     'Use relative paths. Never run candidate code. Keep your reply free of local paths. ')
        if edit:
            instruction+=('Your only editable files are context/harness/AGENTS.md and Markdown skills '
                          'under context/harness/.agents/skills/. No hooks, subagents, commands or executable files. ')
        else:
            instruction+='Read-only reflection. Return the requested format in your answer.'
        answer,elapsed=ask(work,instruction+'\n'+kwargs.get('system','')+'\n'+mission,edit)
        reply=Reply(label=label,text=answer,ok=True,attempts=1,wall_s=elapsed,
                    workspace=work/'context/harness' if edit else None)
        self._calls.append(reply)
        return reply

class CaseCoach:
    def __init__(self):
        self.substrate=CodexSubstrate()
        self.spec=BenchSpec(name='casecoach',runs_root=root/'runs',install_mode='codex_root',
            prompts=BenchPrompts(work='implement and test a Python module for a synthetic interview coach',
                yardstick='correctness, compatibility, nonmutation, maintainability, and public regression tests'),
            channels={'proposer':channel,'selector':channel})
        save(self.base_harness()/'AGENTS.md','Implement the requested task carefully using simple readable code. Verify the result.\n')

    def domain_of(self,task_id):return 'casecoach'
    def task_files(self,task_id):return study/('seed' if task_id=='r1' else 'next')
    def base_harness(self):return root/'base'

    def task_prompt(self,task_id):
        board=study/task_id
        return read(board/'story-case.md')+'\nOwner decisions (decision.md)\n'+read(board/'decision.md')

    def validate_tree(self,harness):
        for path in harness:
            if path!='AGENTS.md' and not re.fullmatch(r'\.agents/skills/[a-z0-9_-]+/SKILL\.md',path):
                raise ValueError('This deployment permits AGENTS.md and Markdown skills only.')

    def execute(self,task_id,harness_dir,run_id,*,timeout=None):
        work=root/'executions'/task_id/run_id.split('/')[-1]/'work'
        shutil.copytree(self.task_files(task_id),work)
        subprocess.run([os.environ['BENCH_GIT'],'init','-q'],cwd=work,check=True)
        files=tree.read_tree(self.substrate.surface(),harness_dir or self.base_harness())
        self.validate_tree(files)
        for path,body in files.items():save(work/path,body)
        ask(work,self.task_prompt(task_id),True)
        return work.parent

    def delivered(self,run_dir):
        return all((run_dir/'work'/f).is_file() for f in (artifacts[:4] if 'r1' in run_dir.parts else artifacts))
    def trajectory(self,run_dir,*,obs_trunc):
        return read(run_dir/'trace.txt')[:obs_trunc]
    def deliverable_files(self,run_dir):
        return {name:read(run_dir/'work'/name) for name in artifacts if (run_dir/'work'/name).is_file()}
    def deliverable_text(self,run_dir):
        return json.dumps(self.deliverable_files(run_dir),sort_keys=True)

if __name__=='__main__':
    adapter=CaseCoach()
    prop=Editors(channel)
    task=sys.argv[1]
    prop.task=task
    ids=['r1'] if task=='r1' else ['r1','r2']
    start=time.monotonic()
    out=schedule.run_domain('casecoach',ids,1,adapter=adapter,prop=prop,runs_root=adapter.spec.runs_root,
                            library_root=root/'library',modes=('agg',),selector_prop=prop)
    out['seconds']=round(time.monotonic()-start,2)
    save(root/(task+'.json'),json.dumps(out,indent=2))
    print(out)
    if out['failed']:raise SystemExit(1)
