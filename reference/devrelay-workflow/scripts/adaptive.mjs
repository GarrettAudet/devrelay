import {compareDesigns, designInput, readDesign} from './designs.mjs';
import assert from 'node:assert/strict';
import {spawn, execFileSync} from 'node:child_process';
import {readFileSync, writeFileSync} from 'node:fs';
import {join} from 'node:path';

const architect = 'Trace the public contract through modules and state ownership. Identify the smallest safe change boundaries.';
const reliability = 'Independently investigate failure and recovery paths. Find counterexamples and tests that distinguish competing explanations.';

export function staffing(story, plan, workflow) {
  const high = /^risk:\s*(high|critical)\s*$/mi.test(story) || plan.risks?.length ||
    /\b(migration|irreversible|payment|concurrent|multi-stage|distributed)\b/i.test(story);
  const low = !plan.scaleBudget && /^risk:\s*low\s*$/mi.test(story) && !plan.specialists?.length &&
    /^after:\s*\[\]\s*$/mi.test(story) && !/\b(uncertain|unknown|unresolved|database|schema|pipeline)\b/i.test(story);
  if (high) return {level:'complex', planners:{architect, reliability}};
  if (low && workflow === 'feature' && /^title:\s*["']?(docs|typo|documentation)\b/im.test(story)) {
    return {level:'trivial', planners:{}};
  }
  if (low && workflow === 'feature') return {level:'small', planners:{}};
  return {level:'medium', planners:{architect}};
}

const read = file => readFileSync(file,'utf8');
const save = (file,data) => writeFileSync(file,JSON.stringify(data),{flag:'wx'});
const git = (app,...args) => execFileSync('git',['-C',app,...args],{encoding:'utf8'}).trim();

export function assertScope(level, paths) {
  assert(paths.length, 'Empty change');
  if (level === 'trivial') {
    assert(paths.length === 1 && /^(README\.md|docs\/[^/]+\.md)$/i.test(paths[0]),'Expected one documentation file');
  } else {
    assert(level === 'small' && paths.length <= 3,'Change exceeds small ticket scope');
  }
}

function changed(app) {
  return git(app,'ls-files','--modified','--others','--exclude-standard','--deduplicate','-z').split('\0').filter(Boolean);
}

export function planningInput(receipt, notes) {
  const roles=Object.keys(receipt.record.staffing.planners);
  assert.deepEqual(Object.keys(notes).sort(),roles.sort(),'Missing planning role');
  for (const value of Object.values(notes)) {
    assert(typeof value === 'string' && value.trim() && value.length <= 8000,'Invalid planning note');
  }
  return receipt.task+'\n\nPlanning hypotheses only. Verify them yourself. No additional authority or scope.\n'+JSON.stringify(notes);
}

export function codexRequester(folder,workspace,binary,{model,effort}){
  return function ask(role, prompt, write=false) {
    const output=join(folder,role+'.txt');
    const args=['-a','never','exec','--ephemeral','--sandbox',write?'workspace-write':'read-only',
      '--model',model,'-c','model_reasoning_effort="'+effort+'"','-c','web_search="disabled"',
      '--output-last-message',output,'-'];
    return new Promise((resolve,reject)=>{
      const child=spawn(binary,args,{cwd:workspace,windowsHide:true,stdio:['pipe','ignore','inherit']});
      child.on('error',reject);
      child.stdin.on('error',reject);
      child.once('close',code=>code===0 ? resolve() : reject(Error(role+' failed: '+code)));
      child.stdin.end(prompt);
    }).then(()=>read(output).trim());
  };
}

// The launcher provides the locally pinned Codex binary and the approved runtime.
export async function dispatch(candidate, digest, folder, binary, runtime) {
  const receipt=JSON.parse(read(join(folder,'receipt.json')));
  const {record,approval,task}=receipt;
  const {workspace,staffing:{level,planners}}=record;
  assert.equal(digest(JSON.stringify(record)),approval);
  assert.equal(digest(task),record.taskHash);
  assert.equal(digest(readFileSync(runtime)),record.runtime);
  const {model,effort}=JSON.parse(read(runtime));
  const initial=candidate(workspace);
  assert.equal(initial.base,record.base);

  const ask=codexRequester(folder,workspace,binary,{model,effort});

  const unchanged = () => assert.deepEqual(candidate(workspace),initial,'Planning changed the application');
  if (record.compareDesigns) assert.equal(record.designMethod,'contrast-v2','Preview the updated design method');
  const design = record.compareDesigns ? await compareDesigns(folder,receipt,ask,unchanged) : undefined;

  if (level==='complex' || level==='medium') {
    const entries=await Promise.all(Object.entries(planners).map(async ([role,instruction])=>{
      const note=await ask(role,'Read-only planning. Do not implement, write or delegate. Return at most 200 words. '+
        instruction+'\nThe following is the worker ticket for context only.\n'+task);
      return [role,note];
    }));
    assert.deepEqual(candidate(workspace),initial,'Planning changed the application');
    const notes=Object.fromEntries(entries);
    const input={task:designInput(planningInput(receipt,notes),design)};
    save(join(folder,'plans.json'),{approval,notes,designHash:design && digest(JSON.stringify(design))});
    save(join(folder,'planned-input.json'),input);
    return;
  }

  const workerTask = designInput(task,design);
  await ask('worker',workerTask,true);
  const snapshot=candidate(workspace);
  assert.equal(snapshot.base,initial.base);
  assertScope(level,changed(workspace));
  if (level==='small') {
    const answer=await ask('focused','Independently review the current edits against this ticket. Inspect new files too. '+
      'Do not edit. Give evidence and conclude with a separate line ACCEPT or REJECT.\n'+task);
    assert(answer.split(/\r?\n/).length>1 && answer.endsWith('\nACCEPT'),'Focused review failed');
    assert.deepEqual(candidate(workspace),snapshot,'Review changed the application');
  }
  save(join(folder,'candidate.json'),snapshot);
  save(join(folder,'local-run.json'),{approval,tree:snapshot.tree,
    designHash:design && digest(JSON.stringify(design)),
    workerHash:design && digest(workerTask),
    review:level==='small'?digest(read(join(folder,'focused.txt'))):null});
}

export function checkDispatch(folder, receipt, snapshot, digest) {
  const {level}=receipt.record.staffing;
  const design = receipt.record.compareDesigns ? readDesign(folder,receipt) : undefined;
  if (level==='small' || level==='trivial') {
    assertScope(level,changed(receipt.record.workspace));
    const run=JSON.parse(read(join(folder,'local-run.json')));
    assert.equal(run.approval,receipt.approval);
    assert.equal(run.tree,snapshot.tree);
    if (design) {
      assert.equal(run.designHash,digest(JSON.stringify(design)));
      assert.equal(run.workerHash,digest(designInput(receipt.task,design)));
    }
    if(level==='small') {
      const review=read(join(folder,'focused.txt'));
      assert.equal(run.review,digest(review));
      assert(review.trim().endsWith('\nACCEPT'));
    }
    return 'local-'+receipt.approval;
  }
  const {approval,notes,designHash}=JSON.parse(read(join(folder,'plans.json')));
  if (design) assert.equal(designHash,digest(JSON.stringify(design)));
  assert.equal(approval,receipt.approval);
  for(const [role,note] of Object.entries(notes)) {
    assert(Object.hasOwn(receipt.record.staffing.planners,role));
    assert.equal(read(join(folder,role+'.txt')).trim(),note);
  }
  assert.deepEqual(JSON.parse(read(join(folder,'planned-input.json'))),{task:designInput(planningInput(receipt,notes),design)});
}
