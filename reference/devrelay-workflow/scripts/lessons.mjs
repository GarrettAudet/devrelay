import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { lstatSync, readFileSync, realpathSync, readdirSync, writeFileSync } from 'node:fs';
import { isAbsolute, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const hash = bytes => createHash('sha256').update(bytes).digest('hex');
const identifier = /^[a-z0-9][a-z0-9-]{0,63}$/;
const read = path => {
  assert(lstatSync(path).isFile(), 'Expected a regular lesson file');
  return readFileSync(path, 'utf8');
};

export const categories = ['preference','project','failure','practice','agent-performance'];
function validate(item) {
  if (item.category !== undefined) assert(categories.includes(item.category),'Unknown category');
  if (item.rule !== undefined) {
    assert.equal(item.rule,'fault-coverage');
    assert.equal(item.workflow,'diagnose');
    assert.equal(item.practice,practice);
  }
  assert(typeof item.id === 'string' && identifier.test(item.id), 'Invalid lesson ID');
  assert(['diagnose','feature','optimize','review'].includes(item.workflow), 'Invalid scope');
  assert(Array.isArray(item.terms) && item.terms.length && item.terms.every(t => typeof t === 'string' && t.trim()), 'Missing matching terms');
  for (const key of ['symptom','cause','fix','practice','evidence']) {
    assert(typeof item[key] === 'string' && item[key].trim() && item[key].length <= 800, 'Invalid ' + key);
  }
}

export function capture(folder, item) {
  validate(item);
  const bytes = JSON.stringify(item,null,2) + '\n';
  writeFileSync(join(folder,item.id+'.json'), bytes, {flag:'wx'});
  return hash(bytes);
}

function entry(folder,id) {
  assert(identifier.test(id), 'Invalid lesson ID');
  const bytes = read(join(folder,id+'.json'));
  const item = JSON.parse(bytes);
  validate(item);
  assert.equal(item.id,id);
  return {item, digest:hash(bytes)};
}

export function approve(folder,id,digest,confirmed) {
  assert(confirmed === '--owner-confirmed', 'Owner confirmation required');
  const saved=entry(folder,id);
  assert.equal(saved.digest,digest,'Changed lesson');
  if (saved.item.rule) {
    writeFileSync(join(folder,id+'.pending'),digest+'\n',{flag:'wx'});
    return;
  }
  writeFileSync(join(folder,id+'.approved'),digest+'\n',{flag:'wx'});
}

export function approvedLessons(directory,folder,workflow,story) {
  if (folder === undefined) return [];
  assert(typeof folder === 'string' && folder && !isAbsolute(folder));
  const path = realpathSync(join(directory,folder));
  const local = relative(realpathSync(directory),path);
  assert(local && !local.startsWith('..') && !isAbsolute(local), 'Lessons must stay under context');
  const words = new Set(story.toLowerCase().match(/[\p{L}\p{N}]+/gu));
  const matches = [];
  for (const file of readdirSync(path).sort()) {
    if (!file.endsWith('.approved')) continue;
    const {item,digest} = entry(path,file.slice(0,-9));
    const approved=read(join(path,file)).trim();
    if (item.rule) {
      const proof=read(join(path,item.id+'.replay'));
      assert.equal(approved,hash(digest+proof),'Changed lesson or replay');
      verifyReplay(JSON.parse(proof),digest);
    } else assert.equal(approved,digest,'Changed lesson');
    if (item.workflow !== workflow) continue;
    const score = item.terms.filter(t => words.has(t.toLowerCase())).length;
    if (score) matches.push({id:item.id, practice:item.practice, rule:item.rule, score});
  }
  return matches.sort((a,b)=>b.score-a.score).slice(0,3);
}

// Surface recurring lessons for review without promoting them.
export function suggest(folder) {
  const groups = new Map();
  for (const file of readdirSync(folder).sort()) {
    if (!file.endsWith('.json')) continue;
    const {item} = entry(folder,file.slice(0,-5));
    const key = JSON.stringify([item.workflow,item.practice]);
    if (!groups.has(key)) groups.set(key,new Map());
    groups.get(key).set(item.evidence,item.id);
  }
  return [...groups.values()].filter(group => group.size >= 2).map(group => [...group.values()]);
}

// Only a rule with an executable discriminator can use this promotion path.
const practice='For every confirmed cause, add an isolated regression test. Show that each detects its own fault and that the suite accepts a correct implementation.';

export function propose(folder,id,history,terms) {
  const misses=history.filter(row=>row.defective && row.passed);
  assert(misses.length,'No missed defect');
  return capture(folder,{id,workflow:'diagnose',category:'failure',terms,rule:'fault-coverage',
    symptom:'Passing checks missed '+misses.length+' known defects.',
    cause:'A green suite was insufficient evidence for these cases.',
    fix:'Run the tests against isolated faults and a clean control.',
    practice,evidence:hash(JSON.stringify(history))});
}

export function verifyReplay(report,digest) {
  assert.equal(report.lesson,digest,'Wrong lesson');
  assert(Array.isArray(report.cases) && report.cases.some(row=>row.defective===false),'Missing clean control');
  const ids=new Set();
  let gains=0;
  for (const {id,defective,before,after} of report.cases) {
    assert(typeof id==='string' && id.trim() && !ids.has(id),'Invalid case');
    ids.add(id);
    assert([defective,before,after].every(x=>typeof x==='boolean'),'Expected pass flags');
    assert.equal(after,!defective,'Miss or false alarm');
    if(defective && before) gains++;
  }
  assert(gains>0,'No improvement');
}

export function replay(folder,id,report) {
  const {item,digest}=entry(folder,id);
  assert(item.rule && read(join(folder,id+'.pending')).trim()===digest,'Approval required');
  verifyReplay(report,digest);
  const history=report.cases.map(({id,defective,before})=>({id,defective,passed:before}));
  assert.equal(hash(JSON.stringify(history)),item.evidence,'Historical cases changed');
  const proof=JSON.stringify(report,null,2)+'\n';
  writeFileSync(join(folder,id+'.replay'),proof,{flag:'wx'});
  writeFileSync(join(folder,id+'.approved'),hash(digest+proof)+'\n',{flag:'wx'});
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [command,folder,...args] = process.argv.slice(2);
  if (command === 'capture') console.log(capture(folder,JSON.parse(read(args[0]))));
  else if (command === 'approve') approve(folder,...args);
  else if (command === 'propose') console.log(propose(folder,args[0],JSON.parse(read(args[1])),args.slice(2)));
  else if (command === 'replay') replay(folder,args[0],JSON.parse(read(args[1])));
  else if (command === 'suggest') console.log(JSON.stringify(suggest(folder)));
  else throw Error('Use capture, approve, suggest, propose or replay');
}
