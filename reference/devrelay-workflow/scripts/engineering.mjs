// Local observations are evidence for discussion. Only lessons.mjs can activate guidance.
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {existsSync, mkdirSync, readdirSync, readFileSync, realpathSync, writeFileSync} from 'node:fs';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {categories} from './lessons.mjs';

const hash = data => createHash('sha256').update(data).digest('hex');
const read = path => JSON.parse(readFileSync(path,'utf8'));
const digest = /^[0-9a-f]{64}$/;
const identifier = /^[a-z][a-z0-9-]{0,63}$/;
const root = fileURLToPath(new URL('../.tools/engineering/',import.meta.url));

export function projectFolder(workspace, storage=root) {
  const git = execFileSync('git',['-C',workspace,'rev-parse','--path-format=absolute','--git-common-dir'],{encoding:'utf8'});
  return join(storage,hash(realpathSync.native(git.trim())));
}

function validate(event) {
  assert(categories.includes(event.category),'Unknown Engineering category');
  assert(['detected','escaped','observed'].includes(event.signal),'Invalid evidence signal');
  assert(typeof event.decision==='string' && identifier.test(event.decision),'Use a stable decision key');
  for(const key of ['feature','choice','observation']){
    assert(typeof event[key]==='string' && event[key].trim() && event[key].length<=500,'Invalid '+key);
  }
  if(event.nextTest!==undefined) {
    assert(typeof event.nextTest==='string' && event.nextTest.trim() && event.nextTest.length<=300,'Invalid proposed experiment');
  }
  assert(Array.isArray(event.evidence) && event.evidence.length>0 &&
    event.evidence.every(ref=>typeof ref.sha256==='string' && digest.test(ref.sha256)),'Missing evidence digest');
}

// One entry per decision, per feature and source. Keep conflicting observations
// visible. Counting distinct features avoids treating retries as new evidence.
function groupKey({category,decision,choice}) {
  return JSON.stringify([category,decision,choice]);
}

export function reflect(events, recent=events) {
  const groups=new Map();
  const counts=Object.fromEntries(categories.map(key=>[key,0]));
  for (const event of events) {
    validate(event);
    const {category,decision,signal,feature}=event;
    const key=groupKey(event);
    if(!groups.has(key)) groups.set(key,{category,decision,choice:event.choice,detected:new Set(),escaped:new Set(),observed:new Set()});
    groups.get(key)[signal].add(feature);
    counts[category]++;
  }
  const findings=[...groups.values()].map(group=>{
    const {decision,category,detected,escaped,observed}=group;
    const verdict=detected.size && escaped.size ? 'mixed' : escaped.size ? 'missed' :
      detected.size ? 'supported' : 'inconclusive';
    const features=[...new Set([...detected,...escaped,...observed])].sort();
    return {category,decision,choice:group.choice,verdict,features,detected:detected.size,escaped:escaped.size,observed:observed.size};
  });
  const priority={mixed:0,missed:1,inconclusive:2,supported:3};
  findings.sort((a,b)=>priority[a.verdict]-priority[b.verdict] ||
    b.features.length-a.features.length || a.decision.localeCompare(b.decision));
  const updated=new Set(recent.map(groupKey));
  // Prefer a concrete test from this batch, then fill any remaining place
  // with an unresolved gap. A frequently observed win needs no extra ceremony.
  const proposals=new Map(recent.filter(row=>row.nextTest).map(row=>[groupKey(row),row.nextTest]));
  const experiments=findings.filter(row=>updated.has(groupKey(row)))
    .filter(row=>row.escaped || (row.verdict==='inconclusive' && row.features.length>=2))
    .sort((a,b)=>Number(proposals.has(groupKey(b)))-Number(proposals.has(groupKey(a))))
    .slice(0,2).map(row=>{
      const fallback=row.escaped
        ? 'Replay the missed case with a targeted check and an unchanged clean control.'
        : 'Compare matched tasks with and without this step. Check quality, false alarms and cost.';
      return {decision:row.decision,choice:row.choice,test:proposals.get(groupKey(row))??fallback};
    });
  return {status:'candidate-only',features:new Set(events.map(e=>e.feature)).size,counts,findings,experiments};
}

// File contents are the identity. Rechecking a receipt cannot add a second vote.
function save(folder,kind,value) {
  const dir=join(folder,kind);
  mkdirSync(dir,{recursive:true});
  const bytes=JSON.stringify(value,null,2)+'\n';
  const id=hash(bytes);
  const file=join(dir,id+'.json');
  try { writeFileSync(file,bytes,{flag:'wx'}); }
  catch(error) {
    if(error.code!=='EEXIST') throw error;
    assert.equal(hash(readFileSync(file)),id,'Changed history');
  }
  return id;
}

function load(folder,kind) {
  const dir=join(folder,kind);
  if(!existsSync(dir)) return [];
  return readdirSync(dir).sort().map(file=>{
    const bytes=readFileSync(join(dir,file));
    const id=hash(bytes);
    assert.equal(file,id+'.json','Changed history');
    return {id,value:JSON.parse(bytes)};
  });
}

export function reflectProject(folder,force=false) {
  const covered=new Set(load(folder,'reflections').flatMap(row=>row.value.sources));
  const records=load(folder,'experiences');
  const pending=records.filter(row=>!covered.has(row.id));
  const previous=new Set(records.filter(row=>covered.has(row.id) && row.value.status==='ready-for-owner-review').map(row=>row.value.feature));
  const weights=new Map();
  for(const {value} of pending) {
    if(value.status==='ready-for-owner-review' && !previous.has(value.feature)){
      weights.set(value.feature,Math.max(weights.get(value.feature)??0,value.complex?2:1));
    }
  }
  const points=[...weights.values()].reduce((sum,n)=>sum+n,0);
  const incident=pending.some(row=>row.value.incident);
  if(!pending.length || (!force && !incident && points<5)){
    return {pending:pending.length,features:weights.size,points};
  }
  const events=records.flatMap(row=>row.value.events);
  const recent=pending.flatMap(row=>row.value.events);
  const report={reason:incident?'incident':force?'requested':'batch',
    sources:records.map(row=>row.id),batch:pending.map(row=>row.id),...reflect(events,recent)};
  return {reflection:save(folder,'reflections',report),...report};
}

export function remember(folder,entry) {
  assert(entry.events.length>0);
  for(const event of entry.events) {
    validate(event);
    assert.equal(event.feature,entry.feature,'Wrong feature');
  }
  const id=save(folder,'experiences',entry);
  return {id,...reflectProject(folder)};
}

export function recordCheck(folder,receipt,tree,reportHash,failed) {
  const {record,approval}=receipt;
  const level=record.staffing?.level??'legacy';
  const feature=record.contextHash??approval;
  const status=failed?'blocked':'ready-for-owner-review';
  const common={feature,signal:'observed',evidence:[{sha256:reportHash}]};
  const events=[{...common,category:'agent-performance',decision:'staffing-'+level,
    choice:'Use '+level+' staffing for '+record.workflow,
    observation:failed?'Review stopped at '+failed+'. Cause unconfirmed.':
      'Required checks passed. Owner acceptance and the benefit of staffing remain unconfirmed.'}];
  if(!failed && record.required.includes('fault-coverage')) events.push({
    ...common,category:'practice',decision:'fault-replay',signal:'detected',
    choice:'Run tests against isolated defects and a clean control',
    observation:'The operator reported all named defects detected and the clean control accepted.'
  });
  if(failed) events.push({...common,category:'practice',decision:'check-'+hash(failed).slice(0,12),
    choice:'Require independent evidence for '+failed,
    observation:'The gate blocked this candidate. Verify whether the issue was in the product or the evidence.'});
  return remember(folder,{feature,approval,tree,status,complex:level==='complex',
    checks:record.required,lessons:record.lessons??[],events});
}

export function annotate(folder,id,note,artifact) {
  assert(typeof id==='string' && digest.test(id),'Invalid experience ID');
  const item=load(folder,'experiences').find(row=>row.id===id)?.value;
  assert(item && item.approval,'Select a recorded check');
  const {category,decision,signal,choice,observation,nextTest,incident=false}=note;
  assert(typeof incident==='boolean');
  const bytes=readFileSync(artifact);
  assert(bytes.length,'Empty evidence');
  const event={feature:item.feature,category,decision,signal,choice,observation,nextTest,
    evidence:[{sha256:hash(bytes)}]};
  return remember(folder,{feature:item.feature,source:id,status:'operator-note',incident,events:[event]});
}

if (process.argv[1]===fileURLToPath(import.meta.url)) {
  const [action,workspace,id,note,artifact]=process.argv.slice(2);
  const folder=projectFolder(workspace);
  let result;
  if(action==='note') result=annotate(folder,id,read(note),artifact);
  else if(action==='reflect') result=reflectProject(folder,true);
  else if(action==='history') result={experiences:load(folder,'experiences'),reflections:load(folder,'reflections')};
  else throw Error('Use history, note or reflect with the application checkout');
  console.log(JSON.stringify(result,null,2));
}
