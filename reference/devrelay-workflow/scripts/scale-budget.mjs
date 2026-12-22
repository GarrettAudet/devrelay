import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';

const positive = n => Number.isFinite(n) && n > 0;
const supported = ['elapsedMs', 'peakMiB', 'rowsRead'];

export function validateBudget(budget) {
  assert(Array.isArray(budget) && budget.length, 'Supply at least one workload');
  const ids = new Set();
  for (const {id, workload, small, large, limits, activeRows} of budget) {
    assert(typeof id === 'string' && /^[a-z][a-z0-9-]{0,63}$/.test(id) && !ids.has(id), 'Invalid or duplicate workload');
    ids.add(id);
    assert(typeof workload === 'string' && workload.trim() && workload.length <= 1000, 'Describe the workload and invariants');
    assert(Number.isSafeInteger(small) && small > 0 && Number.isSafeInteger(large) && large > small, 'Expected increasing sizes');
    if(activeRows!==undefined){
      assert(Number.isSafeInteger(activeRows) && activeRows>0 && activeRows<small,'Invalid retained workload mix');
    }
    assert(limits && Object.keys(limits).length, 'Missing resource limits');
    for (const [metric, limit] of Object.entries(limits)) {
      assert(supported.includes(metric), 'Unknown metric ' + metric);
      assert.deepEqual(Object.keys(limit).sort(), ['maxGrowth','maxLarge'], 'Specify both limits');
      assert(positive(limit.maxGrowth) && positive(limit.maxLarge), 'Limits must be positive');
    }
  }
}

export function validateHistory(budget){
  const retained=budget.filter(row=>row.activeRows!==undefined);
  assert(retained.length,'Missing retained profile');
  const paired=new Set();
  for(const row of retained){
    const fresh=budget.find(item=>item.id===row.freshId);
    assert(fresh && fresh.activeRows===undefined && !paired.has(fresh.id),'Expected distinct freshId');
    assert(fresh.small===row.small && fresh.large===row.large,'Mismatched history sizes');
    assert.deepEqual(Object.keys(fresh.limits).sort(),Object.keys(row.limits).sort(),'Mismatched history metrics');
    paired.add(fresh.id);
  }
}

function median(values) {
  return [...values].sort((a,b) => a-b)[1];
}

// The independent operator controls the measurements. Derive the verdict from
// raw observations, never from an agent-supplied summary or rounded ratios.
export function assessScale(budget, runs) {
  validateBudget(budget);
  assert(Array.isArray(runs) && runs.length === budget.length * 6, 'Expected three trials at each size');
  const paired=new Set(budget.filter(row=>row.freshId!==undefined).map(row=>row.freshId));
  if(paired.size)validateHistory(budget);
  const results = [];
  for (const {id, small, large, limits, activeRows} of budget) {
    const samples = new Map();
    for (const size of [small,large]) {
      const group = runs.filter(row => row.id === id && row.size === size);
      assert.deepEqual(group.map(row => row.trial).sort(), [1,2,3], 'Missing or duplicate trials for ' + id);
      for (const row of group) {
        if(paired.has(id)){
          assert.equal(row.activeRows,size,'Wrong fresh count for '+id);
          assert.equal(row.historyRows,0,'Fresh data includes history for '+id);
        }
        if(activeRows!==undefined){
          assert.equal(row.activeRows,activeRows,'Wrong active count for '+id);
          assert.equal(row.historyRows,size-activeRows,'Wrong history count for '+id);
        }
        assert.equal(row.correct, true, 'Incorrect output for ' + id);
        for (const metric of Object.keys(limits)) {
          assert(positive(row[metric]), 'Missing or invalid ' + metric);
        }
      }
      samples.set(size,group);
    }
    for (const [metric, {maxLarge, maxGrowth}] of Object.entries(limits)) {
      const baseline = median(samples.get(small).map(row => row[metric]));
      const measured = median(samples.get(large).map(row => row[metric]));
      const growth = measured / baseline;
      const pass = measured <= maxLarge && growth <= maxGrowth;
      results.push({id,metric,baseline,measured,growth,maxLarge,maxGrowth,pass});
    }
  }
  return results;
}

export function checkScale(record, approval, tree, evidence) {
  assert.equal(evidence.approval, approval, 'Scale evidence belongs to another approval');
  assert.equal(evidence.tree, tree, 'Scale evidence belongs to another candidate');
  if(record.risks?.includes('retained-history'))validateHistory(record.scaleBudget);
  const results = assessScale(record.scaleBudget, evidence.runs);
  const failures = results.filter(row => !row.pass);
  assert(!failures.length, 'Scale budget exceeded ' + JSON.stringify(failures));
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [budgetFile, measurements] = process.argv.slice(2);
  const read = file => JSON.parse(readFileSync(file,'utf8'));
  const results = assessScale(read(budgetFile), read(measurements).runs);
  console.log(JSON.stringify(results,null,2));
  if (results.some(row => !row.pass)) process.exitCode = 1;
}
