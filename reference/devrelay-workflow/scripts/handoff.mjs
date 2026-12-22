import { parseChallengeJSON, challengeSpec, checkChallenge, runChallenge, readChallenge } from './challenge.mjs';
import { targetedStaffing, checkProbes } from './investigations.mjs';
import { projectFolder, recordCheck } from './engineering.mjs';
import { validateBudget, checkScale, validateHistory } from './scale-budget.mjs';
import { codexRequester, staffing, checkDispatch, dispatch } from './adaptive.mjs';
import { workflow, evaluate } from './workflow.mjs';
import { deliveryPolicy, finalReviews } from './delivery-policy.mjs';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync, realpathSync, lstatSync } from 'node:fs';
import { dirname, join, relative, resolve, isAbsolute } from 'node:path';
import { fileURLToPath } from 'node:url';
import { verifyLibrary } from './specialists.mjs';

const studio = fileURLToPath(new URL('../', import.meta.url));
const json = path => JSON.parse(readFileSync(path, 'utf8'));
export const digest = data => createHash('sha256').update(data).digest('hex');

function localFile(directory, path) {
  assert(path && !isAbsolute(path), 'Relative file required');
  const file = realpathSync(resolve(directory, path));
  const name = relative(realpathSync(directory), file);
  assert(!name.startsWith('..') && !isAbsolute(name), 'Reference escapes its directory');
  return file;
}

export function prepare(story, context, workspace, base, root = studio) {
  const plan = json(context);
  const text = readFileSync(story, 'utf8');
  assert.equal(digest(text), plan.storyHash, 'Story changed');
  assert(Array.isArray(plan.required) && plan.required.length, 'Mandatory checks missing');
  assert(plan.required.every(id => /^[a-z][a-z0-9-]+$/.test(id) && typeof id === 'string'));
  assert.equal(new Set(plan.required).size, plan.required.length, 'Duplicate check');
  const risks = plan.risks ?? [];
  const {required, guidance} = deliveryPolicy(risks, plan.required);
  const selected = workflow(text, plan, dirname(context));
  const needsBudget = selected.name === 'optimize' || risks.includes('scale-sensitive');
  let scaleBudget;
  if (plan.scaleBudget !== undefined) {
    const ref = plan.scaleBudget;
    const bytes = readFileSync(localFile(dirname(context),ref.path));
    assert.equal(digest(bytes),ref.sha256,'Scale budget changed');
    scaleBudget = JSON.parse(bytes.toString('utf8').replace(/^\uFEFF/,''));
    validateBudget(scaleBudget);
    if (!required.includes('scalability')) required.push('scalability');
  } else {
    assert(!needsBudget && !required.includes('scalability'), 'Confirm workload limits and provide -ScaleBudget');
  }
  if(risks.includes('retained-history'))validateHistory(scaleBudget);
  let investigations;
  let team=staffing(text,plan,selected.name);
  if(plan.investigations!==undefined){
    const ref=plan.investigations;
    const bytes=readFileSync(localFile(dirname(context),ref.path));
    assert.equal(digest(bytes),ref.sha256,'Investigation file changed');
    investigations=JSON.parse(bytes.toString('utf8').replace(/^\uFEFF/,''));
    team=targetedStaffing(investigations);
    if(!required.includes('assumption-probes'))required.push('assumption-probes');
  }else{
    assert(!required.includes('assumption-probes'),'Provide -Investigation for assumption probes');
  }
  if (!required.includes(selected.check)) required.push(selected.check);
  for(const rule of selected.rules) if(!required.includes(rule)) required.push(rule);
  const instruction = selected.name === 'review'
    ? 'Review the ticket and application without making changes.'
    : 'Implement this approved ticket locally. Do not commit or publish.';
  const blocks = [instruction, text, guidance, selected.guidance];
  if(investigations){
    blocks.push('Test each approved assumption against its control and counterexample. '+
      'Preserve the declared outcomes. Independent verification is required.\n'+JSON.stringify(investigations));
  }
  if (scaleBudget) {
    blocks.push('Approved scalability limits. Preserve correctness at both sizes. Use three trials per size. ' +
      'The large median and large-to-small median ratio must meet every limit.\n' + JSON.stringify(scaleBudget));
  }
  assert(Array.isArray(plan.references) && plan.references.length, 'Context missing');
  const library = plan.specialists?.length ? verifyLibrary(root) : {};
  for (const name of plan.specialists ?? []) {
    assert(Object.hasOwn(library, name), 'Unknown specialist');
    blocks.push('Planning source: ' + name + ' @ ' + library[name].commit);
  }
  for (const ref of plan.references) {
    const data = readFileSync(localFile(dirname(context), ref.path), 'utf8');
    assert.equal(digest(data), ref.sha256, 'Reference changed: ' + ref.path);
    assert(data.trim() && data.length <= 16000, 'Empty or excessive context');
    blocks.push('Project context from ' + ref.path + '\n' + data);
  }
  blocks.push('Independent checks required before acceptance: ' + required.join(', '));
  const runtime = digest(readFileSync(join(root, 'integration/runtime.json')));
  const task = blocks.join('\n\n');
  // Keep held-out verification out of the worker and ordinary reviewer prompts.
  let challenge;
  assert(!required.includes('diverse-review'),'Use -Challenge to require diverse-review');
  if(plan.challenge!==undefined){
    const ref=plan.challenge;
    const bytes=readFileSync(localFile(dirname(context),ref.path));
    assert.equal(digest(bytes),ref.sha256,'Challenge specification changed');
    challenge=challengeSpec(JSON.parse(bytes.toString('utf8').replace(/^\uFEFF/,'')));
    for(const item of plan.references){
      assert(item.sha256!==ref.sha256 && item.sha256!==challenge.referenceSha256,'Keep challenge and reference out of worker context');
    }
    required.push('diverse-review');
  }
  if (plan.compareDesigns !== undefined) {
    assert(plan.compareDesigns === true && selected.name === 'feature' && team.level !== 'trivial',
      'Design comparison requires a nontrivial feature ticket');
  }
  const record = { designMethod:plan.compareDesigns ? 'contrast-v2' : undefined,
    compareDesigns:plan.compareDesigns, challenge, workspace: realpathSync(workspace), base, runtime, required, risks,
    dispatchVersion:2, scaleBudget, investigations, staffing:team, workflow:selected.name, evaluation:selected.check, lessons:selected.lessons,
    taskHash: digest(task), contextHash: digest(readFileSync(context)), library };
  return { task, record, approval: digest(JSON.stringify(record)) };
}

// Hash the actual checkout including newly created files. No staging or temporary commit.
export function candidate(workspace) {
  const git = (...args) => execFileSync('git', ['-C', workspace, ...args], { encoding: 'utf8' });
  const paths = git('ls-files', '--cached', '--others', '--exclude-standard', '-z').split('\0').filter(Boolean);
  const files = [...new Set(paths)].sort().map(name => {
    const file = join(workspace, name);
    try {
      assert(lstatSync(file).isFile(), 'Unsupported file or submodule: ' + name);
      return [name, digest(readFileSync(localFile(workspace, name)))];
    } catch (error) {
      if (error.code === 'ENOENT') return [name, null];
      throw error;
    }
  });
  return { base: git('rev-parse', 'HEAD').trim(), tree: digest(JSON.stringify(files)) };
}

export function checkEvidence(receipt, workspace, reportPath, cases) {
  const { record, approval } = receipt;
  assert(Array.isArray(record.required) && record.required.length, 'Mandatory checks missing');
  assert.equal(approval, digest(JSON.stringify(record)), 'Changed receipt');
  assert.equal(record.workspace, realpathSync(workspace), 'Wrong workspace');
  const current = candidate(workspace);
  assert.equal(current.base, record.base, 'Wrong base');
  const report = json(reportPath);
  assert.equal(report.approval, approval, 'Wrong run');
  assert.equal(report.tree, current.tree, 'Stale candidate');
  assert.deepEqual(report.results.map(r => r.id).sort(), [...record.required].sort(), 'Wrong evidence set');
  if (record.workflow === 'review') {
    const changes = execFileSync('git',['-C',workspace,'status','--porcelain']);
    assert.equal(changes.length,0,'Review changed the checkout');
  }
  for (const result of report.results) {
    try {
      assert.equal(result.status, 'pass', 'Missing or failed check: ' + result.id);
      const artifact = readFileSync(localFile(dirname(reportPath), result.file));
      assert(artifact.length && digest(artifact) === result.sha256, 'Changed evidence: ' + result.id);
      if (result.id === 'scalability' && record.scaleBudget) {
        checkScale(record,approval,current.tree,JSON.parse(artifact));
      }
      if (result.id==='assumption-probes' && record.investigations) {
        checkProbes(receipt,current.tree,JSON.parse(artifact));
      }
      if (result.id==='diverse-review' && record.challenge) {
        checkChallenge(receipt,current.tree,parseChallengeJSON(artifact.toString('utf8')),cases);
      }
      if (result.id==='fault-coverage') {
        const {control,defects}=JSON.parse(artifact);
        assert(control===true && Array.isArray(defects) && defects.length,'Missing control or fault');
        assert(defects.every(row=>typeof row.id==='string' && row.id.trim() && row.detected===true),'Undetected fault');
        assert.equal(new Set(defects.map(row=>row.id)).size,defects.length,'Duplicate fault');
        const replay=report.results.find(row=>row.id==='diagnostic-replay');
        assert(replay,'Expected diagnostic replay');
        const incidents=json(localFile(dirname(reportPath),replay.file));
        assert.deepEqual(defects.map(row=>row.id).sort(),incidents.map(row=>row.id).sort(),'Incomplete fault coverage');
      }
      if (record.workflow && result.id === record.evaluation) evaluate(record.workflow,artifact);
    } catch(error) {
      error.failedCheck=result.id;
      throw error;
    }
  }
  return { status: 'ready-for-owner-review', approval, tree: current.tree };
}

// The local operator owns the report. Recheck completed execution and the sealed tree,
// even if a report for a later edit claims to have passed.
export function review(receiptPath, workspace, reportPath) {
  const folder = dirname(receiptPath);
  const receipt = json(receiptPath);
  assert.equal(digest(receipt.task), receipt.record.taskHash, 'Changed task');
  const snapshot = json(join(folder, 'candidate.json'));
  const cases=receipt.record.challenge?readChallenge(folder,receipt,snapshot):undefined;
  if (receipt.record.staffing) {
    const runId = checkDispatch(folder, receipt, snapshot, digest);
    if (runId) {
      const verdict = checkEvidence(receipt, workspace, reportPath, cases);
      assert.equal(verdict.tree, snapshot.tree, 'Changed after review');
      assert.equal(receipt.record.base, snapshot.base, 'Changed seed');
      return {...verdict, runId};
    }
  }
  const events = readFileSync(join(folder, 'events.jsonl'), 'utf8').trim().split(/\r?\n/).map(line => JSON.parse(line));
  const last = events.at(-1);
  assert(last.runId && last.runId === events[0].runId, 'Wrong execution');
  assert.equal(last.status?.terminalResult?.status, 'succeeded', 'Controller incomplete');
  if (receipt.record.risks) {
    finalReviews(events, json(join(folder, 'reviews.json')));
  }
  const verdict = checkEvidence(receipt, workspace, reportPath, cases);
  assert.equal(verdict.tree, snapshot.tree, 'Changed after review');
  assert.equal(receipt.record.base, snapshot.base, 'Changed seed');
  return { ...verdict, runId: last.runId };
}

// Only the operator CLI records an experience. Library replays stay read-only.
// Memory problems must neither turn a rejection into a pass nor trigger dispatch.
export function operatorCheck(receiptPath,workspace,reportPath,storage) {
  const receipt=json(receiptPath);
  const snapshot=json(join(dirname(receiptPath),'candidate.json'));
  const reportHash=digest(readFileSync(reportPath));
  function verifyBindings() {
    assert.deepEqual(receipt,json(receiptPath),'Receipt changed during verification');
    assert.equal(digest(readFileSync(reportPath)),reportHash,'Report changed during verification');
    assert.deepEqual(candidate(workspace),snapshot,'Unreviewed tree');
  }
  function record(failed) {
    const folder=projectFolder(workspace,storage);
    return recordCheck(folder,receipt,snapshot.tree,reportHash,failed);
  }
  let verdict;
  try { verdict=review(receiptPath,workspace,reportPath); }
  catch(error) {
    if(error.failedCheck){
      try { verifyBindings(); error.experience=record(error.failedCheck); }
      catch(problem) { error.memoryError=problem.message; }
    }
    throw error;
  }
  verifyBindings();
  try { return {...verdict,experience:record()}; }
  catch(error) { return {...verdict,memoryError:error.message}; }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [action, ...args] = process.argv.slice(2);
  if (action === 'prepare') console.log(JSON.stringify(prepare(...args)));
  else if (action === 'dispatch') await dispatch(candidate,digest,...args);
  else if (action === 'challenge') {
    const [folder,binary,runtime]=args;
    const receipt=json(join(folder,'receipt.json'));
    assert.equal(digest(readFileSync(runtime)),receipt.record.runtime,'Runtime changed');
    const {workspace}=receipt.record;
    const ask=codexRequester(folder,workspace,binary,json(runtime));
    await runChallenge(receipt,folder,json(join(folder,'candidate.json')),()=>candidate(workspace),
      prompt=>ask('challenge',prompt),digest);
  }
  else if (action === 'snapshot') console.log(JSON.stringify(candidate(args[0])));
  else if (action === 'check') {
    console.log(JSON.stringify(operatorCheck(...args.slice(0,3))));
  } else throw Error('Use prepare, dispatch, challenge, snapshot or check');
}
