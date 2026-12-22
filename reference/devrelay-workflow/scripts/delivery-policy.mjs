import assert from 'node:assert/strict';

// BMAD records the applicable risks in the reviewed context. The model cannot
// remove a check by omitting it from its own plan or implementation.
const controls = {
  'retained-history': {
    checks: ['scalability'],
    rule: 'Measure fresh and accumulated data separately. Keep the active set fixed while history grows. Verify output, row counts and both resource limits in each profile.'
  },
  'scale-sensitive': {
    checks: ['scalability'],
    rule: 'Trace the operation that grows with input size. Test representative load and confirm output invariants at both sizes.'
  },
  'opaque-keys': {
    checks: ['identity-roundtrip'],
    rule: 'Preserve distinct opaque strings across storage and replay, including separator characters, embedded zeroes and unpaired UTF-16 code units. Check tenant boundaries and exact field round-trips.'
  },
  'provider-boundary': {
    checks: ['provider-contract', 'provider-clean-exit'],
    rule: 'Keep provider-specific payloads and receipt parsing separate from authorization. Reject invalid receipt types before any asynchronous unwrapping. Use one source of truth for supported providers. Run the adapter in a child process with strict rejection handling. A rejected Promise nested in a receipt must produce the agreed failure result AND a clean exit.'
  },
  'schema-upgrade': {
    checks: ['read-contention'],
    rule: 'Use a focused migration routine. On an up-to-date database, reads must not reserve the writer lock. Recheck the schema after acquiring a lock for a real upgrade. Verify old files and a read while an unrelated write reservation is held.'
  },
  'irreversible-action': {
    checks: ['process-loss', 'revocation-overlap'],
    rule: 'Persist a recoverable attempt before the external call. Keep one stable key, do not hold a write transaction during I/O, and never overwrite a durable success with a late failure. Test an abrupt process exit after acceptance and before the receipt is saved. Resume using the agreed recovery interface without duplicating the effect. Test a permission withdrawal committed while the attempt waits to write. At the durable decision, check current permission and reserve the effect atomically. A withdrawal that wins must prevent the external call.'
  }
};

export function deliveryPolicy(risks, extraChecks) {
  assert(Array.isArray(risks) && new Set(risks).size === risks.length, 'Expected distinct risks');
  const required = new Set(['reviews', 'native-tests', 'contract', 'regressions']);
  const guidance = [
    'Delivery rules',
    'Worker: keep changes small and readable. Preserve old callers and tests. Explain the changed flow, state and limits in the project guide.',
    'Acceptance reviewer: exercise the running public interface, reopen stored state and try the important failure path.',
    'Code reviewer: trace the riskiest state transition, dependencies and affected callers. Check that tests fail for a real defect.',
  ];
  for (const risk of risks) {
    assert(typeof risk === 'string' && Object.hasOwn(controls, risk), 'Unknown risk: ' + risk);
    for (const check of controls[risk].checks) required.add(check);
    guidance.push(controls[risk].rule);
  }
  for (const check of extraChecks) required.add(check);
  return { required: [...required], guidance: guidance.join('\n') };
}

export function finalReviews(events, logs) {
  const last = new Map();
  for (const event of events) {
    if (event.runId !== events[0].runId) continue;
    const executions = event.status?.activeExecutions ?? [];
    // A new build invalidates every earlier approval, even from a passing reviewer.
    if (executions.some(active => active.node === 'worker')) {
      last.clear();
      continue;
    }
    for (const active of executions) {
      if (active.node === 'acceptance' || active.node === 'code') last.set(active.node,active.execution);
    }
  }
  const results = {};
  for (const node of ['acceptance','code']) {
    const execution = last.get(node);
    assert(execution, 'No observed review for ' + node);
    const result = logs.findLast(entry => entry.execution === execution && entry.runId === events[0].runId);
    assert.equal(result?.verdict,'accepted','Final reviewer did not accept: ' + node);
    results[node] = result;
  }
  assert.notEqual(results.code.execution,results.acceptance.execution);
  return results;
}
