import assert from 'node:assert/strict';

const roles=['architect','reliability','performance'];

// Only the ticket can choose a question. Planners offer hypotheses, never verdicts.
export function targetedStaffing(items){
  assert(Array.isArray(items) && items.length>0 && items.length<=6,'Choose one to six investigations');
  const ids=new Set();
  const planners={};
  for(const {id,role,question,control,challenge} of items){
    assert(typeof id==='string' && /^[a-z][a-z0-9-]{0,63}$/.test(id) && !ids.has(id),'Invalid or duplicate investigation');
    ids.add(id);
    assert(roles.includes(role),'Unknown investigation role');
    for(const text of [question,control,challenge]){
      assert(typeof text==='string' && text.trim() && text.length<=500,'Expected a question and two observable outcomes');
    }
    planners[role]??='Investigate as the '+role+' specialist. For each ID cite the relevant code, a concrete counterexample, '+
      'a discriminating test and the smallest safe design. Distinguish observations from predictions.';
    planners[role]+='\n'+id+': '+question;
  }
  return {level:'complex',planners};
}

export function checkProbes({approval,record},tree,report){
  assert.deepEqual(Object.keys(report).sort(),['approval','observations','tree'],'Unexpected probe fields');
  assert.equal(report.approval,approval,'Wrong probe approval');
  assert.equal(report.tree,tree,'Stale probe tree');
  const {observations}=report;
  assert(Array.isArray(observations) && observations.length===record.investigations.length,'Incomplete probe set');
  for(const {id,control,challenge} of record.investigations){
    const row=observations.find(item=>item.id===id);
    assert(row,'Missing probe '+id);
    assert.deepEqual(Object.keys(row).sort(),['challenge','control','id'],'Unexpected observation fields');
    assert.equal(row.control,control,'Control mismatch for '+id);
    assert.equal(row.challenge,challenge,'Counterexample failed for '+id);
  }
}
