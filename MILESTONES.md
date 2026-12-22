# DevRelay delivery milestones

Execution plan adopted 2026-09-21 following the user's instruction to finish, test, and establish reliability at each milestone before proceeding. The full product objective remains unchanged.

**Current milestone: M1. No milestone is accepted yet.** Reviewed component candidates and synthetic tests are useful evidence, but do not establish an accepted product milestone.

This is an execution and reporting plan, not a replacement RequirementsBaseline, WorkBaseline, dependency graph, Gate, or completion ledger. Existing approved dependencies and owning lifecycle checks remain authoritative. All 28 approved work items are mapped below exactly once.

## Advancement rule

1. Finish a bounded usable result for the current milestone. Use the pinned native Zeroshot engine for implementation, independent acceptance/code review, and repair. Preparation and diagnostic helpers may use explicitly bound direct sub-agents; report the distinction.
2. Test the actual integrated candidate at the milestone's stated boundary. Preserve source revision, configuration, commands, native receipts, results, and relevant traceability.
3. Run independent review, applicable regression/security checks, and failure/restart tests. Exercise the critical path in three fresh processes, including retry/recovery behavior, with no unexplained failures or duplicate effects. Full expensive regression is not blindly repeated; repeat it when changes or failures invalidate its evidence.
4. Repair failures and rerun affected acceptance checks. Preserve failed runs. No disabling checks, enlarging a timeout to disguise a defect, or substituting mocks for required real execution.
5. Complete the owning verification/integration and milestone acceptance record. Publish the milestone's reviewed source and concise results to GitHub within the existing authorization. Only then start new capability work for the next milestone.

Parallelize independent work within the current milestone. Preserve existing later-milestone candidates; do not discard them or start further feature expansion to avoid a failing gate. Finish currently running useful tests instead of restarting them.

## M1 — One trustworthy engineering change, end to end

**Status: in progress.**

Latest result: the corrected Node 24 regression finished with 1,426 passing tests, five failures, and two reviewed historical-fixture skips. Four failures are Git ownership errors under the sandbox account. The fifth reproduces only on the performance candidate: shared immutable references cause a negative-test mutation to invalidate its checkpoint before reaching the intended guard. Diagnosis and bounded owner-account checks precede any full rerun. No full-regression pass or milestone acceptance is claimed.

Current correction checkpoint: all four Git-related failures passed a bounded repository-owner rerun with the unchanged explicit environment (4/4, zero skips). Independent probes confirmed the remaining failure is fixture aliasing, with immutable API isolation intact. Native Zeroshot successor MES-WINDOWS-PERFORMANCE-REGRESSION-20260922 completed in isolated mwp5 with nine changes. Worker and both independent reviewers each passed 49 focused tests. Recorded execution replay made zero calls; independently reviewed construction settlement applied three transitions and fresh replay made zero writes/calls. Fresh full-source binding validated 14 inputs and retained all 25 duties. Independent scope review preserved 258 entrypoints and 1,433 identities. All 5,873 source/runtime pins passed parent comparison and owner-account preflight. The corrected full Node 24 suite is now running; the milestone remains unaccepted. The failed full Node 24 run used the corrected PowerShell path and pinned Java/tool dependencies (5,873 pins). Parent preflight and exact descriptor comparison passed; test commands, coverage and time limits are unchanged. The prior attempt passed its first partition and failed Java extraction in its second; raw failure evidence is preserved. The final collector passed independent real Node 22 and 24 three-child runs and 45 negative checks each. Eight short matched baseline/candidate checkpoint measurements preserved identical fixture bytes but showed no general speedup or reduction in parse/stringify operations; these are supporting diagnostics, not whole-CLI performance acceptance. The preintegration versus integrated-source verification wording needs explicit clarification; neither stage is being marked passed prematurely.

Latest checkpoint (2026-09-22): the missing quarantine-resolution operation completed native Zeroshot implementation and two independent reviews. The reviewed host applied it to the actual failed traceability attempt, preserving the original quarantine and creating the replacement claim. Immediate replay made zero executor calls. Replacement native run `MES-FORMAL-TRACE-RECOVERED-20260921` succeeded with both independent reviews accepting the 21-file traceability repair; execution replay made zero calls. Its construction settlement is complete through the independently reviewed recovery-aware runtime. Three transitions were applied; fresh-process replay performed zero writes and zero executor calls. Completion ledger remains empty; M1 is not accepted.

Deliver one real change through WorkExecution, complete evidence-based verification, owning Gate approval, real local Git integration, traceability and durable completion recording. Prove that a restart/retry preserves the result without rerunning effects. Resolve the graph-history allocation failure and applicable Windows processing bottleneck needed for this path.

Verification preparation: host v7 corrected a decoder-version mismatch found by independent review; 34/34 bounded tests passed again independently, including actual controlled and composite receipt-loading paths. Independent source-scope review reproduced 264 test entrypoints and 1,521 registration identities. The two source-declared historical-fixture skips remain visible and earn no passing or duty credit. Host v8 now supports the explicit 1.9-to-1.10 transition while preserving the exact retained graph anchor; independent review passed 37 inherited tests and an actual SQLite transition/Gate/restart probe. Actual trace3 binding now validates 14 inputs and preserves all 27 duties; a missing raw-digest field found by actual host preflight was repaired and independently accepted (18 bounded tests pass). Host preflight reaches the expected missing-evidence boundary. The prerequisite audit selected performance-first formal verification using the trace3 verifier runtime with the separate, exact performance candidate. Its own test scope is independently reviewed: 258 entrypoints and 1,433 identities. The Node22/24 collector successor passed independent bounded review (25 tests plus malformed-event and environment-injection rejection probes). Actual performance input preflight rejected the older invocation’s forbidden snapshotId; a fresh Zeroshot successor now uses the corrected schema-valid preparer. Its worker and both native independent reviews passed 41 focused tests each. The native run succeeded with eight changes and zero-call execution replay; independently reviewed construction settlement applied three transitions and fresh-process replay made zero writes/calls. Actual formal binding now validates 14 inputs and derives this performance candidate’s 25 duties; actual host preflight reaches the missing-evidence boundary. Full formal Node22/24 evidence remains pending. Complete duty evidence, owning Gate, real Git integration and completion recording remain pending. These are component results, not full regression or M1 acceptance.

Acceptance:
- Actual approved inputs and all 27 current verification duties are preserved and checked, with real scoped test/review evidence.
- Same-Core verification-to-integration handoff works with genuine branded replay; no serialized receipt is treated as authority.
- Real Git result and authoritative completion entry agree with the exact verified change.
- Tampering, stale heads, missing evidence and failed review prevent approval; target drift/retry produces no duplicate Git effect.
- All four required retained contract-version proofs pass on their explicitly pinned support source.
- Relevant Windows runs meet existing bounds; memory/allocation failures are resolved and measured.

Work items: `WI-MES-FORMAL-VERIFICATION-CLOSURE`, `WI-MES-FORMAL-COMPLETION-HANDOFF`, `WI-MES-CG-PREDECESSOR-ACTIVATION`, `WI-MES-WINDOWS-VERIFY-PERFORMANCE`.

Current evidence: verification and integration candidates have native independent approvals and settled construction records; combined production APIs passed 32 synthetic compatibility tests after a proposed fixture-only migration. Windows Desktop tests passed 14/14 in 67.8 minutes under unchanged per-command bounds, with independent performance reviews passing. The missing CandidateWorkspace contract completed native implementation, rejection/repair and both reviews. Host v3 repairs passed independent review (27 tests plus 5 probes). Actual input preflight exposed a schema-forbidden snapshotId in the older construction repository snapshot; the independently reviewed preparer correction was used for a fresh Zeroshot execution. That 18-file candidate completed both native reviews; all 14 actual verification inputs pass their owning schemas, all 27 duties remain present, and execution replay makes zero effects. Its construction record is reconciled and replays without writes. Older invalid attempts remain preserved. Independent test-evidence review found an inherited NODE_OPTIONS injection path; controlled collection is being repaired before formal use. Positive formal CLI acceptance, real Git/ledger closure and successful retained contract history remain outstanding.

## M2 — Modular workflows and native parallel agents

**Status: waiting for M1 acceptance; existing candidates retained.**

Deliver ready-made workflows with swappable modules, adapters and agent settings, safe existing-project handoffs, preparation and recovery, operated through the installed Windows Desktop path.

Acceptance: run two supported configurations on a representative project; reject an incompatible configuration before effects; run independent ready tasks concurrently through Zeroshot; demonstrate independent rejection/repair, cancellation and restart without lost or duplicated work. Verify the resulting source through the M1 path.

Work items: `WI-MES-COMPOSITION`, `WI-MES-PREPARATION-LIBRARY`, `WI-MES-PREPARATION`, `WI-MES-CHANGE-HANDOFF`, `WI-MES-RECOVERY`, `WI-MES-ZEROSHOT`.

## M3 — Meta-Harness experiments and controlled improvement

**Status: waiting for M2 acceptance; existing library candidates retained.**

Deliver real bounded source-code trials, Windows process/filesystem/resource isolation, independent held-out evaluation, and controlled activation/rollback.

Acceptance: execute actual baseline and candidate agent configurations with disjoint held-out evaluation; preserve attributable execution/cost evidence or explicitly report incomparability; reject harmful or unproven candidates; demonstrate activation, rollback and restart. Measure effectiveness rather than claiming optimization from library tests alone.

Work items: `WI-MES-EXPERIMENT-LIBRARY`, `WI-MES-CODE-EXPERIMENT`, `WI-MES-EVALUATION-LIBRARY`, `WI-MES-EVALUATION`, `WI-MES-ACTIVATION-LIBRARY`, `WI-MES-ACTIVATION`.

## M4 — Traceability, ProjectMemory and operator control

**Status: waiting for M3 acceptance.**

Deliver usable provenance and coverage queries, experiment/configuration history, durable memory recovery and operator controls over actual runs.

Acceptance: follow a requirement through change, tests, review and integration; show candidate versus approved evidence correctly; restore exact context after restart; prove pause/cancel/retry/approval controls, stale-control rejection and appropriate redaction without bypassing owning authority.

Work items: `WI-MES-TRACE`, `WI-MES-OPERATOR`. ProjectMemory and traceability obligations already attached to other work items remain required there as well.

## M5 — Installed Windows release and whole-product acceptance

**Status: waiting for M4 acceptance.**

Deliver the packed, deliberately installed Windows Desktop product and its complete release workflow.

Acceptance: install the exact package/plugin candidate into a fresh test setup, execute the representative complete workflow, pass the applicable Windows CI matrix and release/catalog byte checks, verify all release artifacts/effects/identities/quality/Gate/trace contracts, then complete SystemVerification and BusinessAcceptance through their normal workflows.

Work items: `WI-MES-ACCEPTANCE`, `WI-RP-ARTIFACT-CONTRACTS`, `WI-RP-IDENTITY-ROUTING`, `WI-RP-NATIVE-MATERIALIZATION`, `WI-RP-ADAPTER-EFFECTS`, `WI-RP-VERIFY-POLICY`, `WI-RP-GATE-SUMMARY`, `WI-RP-TRACEABILITY`, `WI-RP-REGRESSION`, `WI-RP-WINDOWS-E2E`.

## M6 — Reliability-only qualification

**Status: waiting for full capability acceptance.**

No feature expansion. Repeat representative installed workflows and experiment cycles across supported configurations, cold starts and recovery scenarios. Record timings, resource use, output effectiveness and failures. Fix observed failures, then rerun affected evidence until the agreed regression and reliability matrix is consistently green on the same candidate.

## Progress reporting

Report the current milestone, its tested result, exact failing or missing acceptance condition, and next gate. Separate implemented, tested, integrated and accepted states. Estimate only the next measurable gate when there is supporting runtime evidence; do not invent a whole-project ETA.





## 2026-09-22: complete regression collected; evidence coordinate mismatch

The corrected native Zeroshot candidate completed all three Node 24 regression partitions: 1,431 passed, two approved historical skips, zero failed/cancelled/TODO. All three raw command receipts have exitCode 0, timedOut false, and validationError null. The wrapper session 58001 terminated with exit 1 because exact scope validation rejected 16 nested test identities: source-derived columns pointed to `t` while runtime columns pointed two characters later to `test`. Counts, names, files and lines agree. Independent diagnosis is in progress; no passing formal evidence or M1 acceptance is inferred from this observation.

Raw evidence is preserved at `verification/regression-verification-prep/runner/full24-2026-09-21T19-55-45.045Z` under the modular-engineering dogfood cycle. The final partition ended at 2026-09-21T20:59:23.712Z. Do not poll session 58001 or repeat the full suite before resolving inventory interpretation. Node 22 Desktop collection was launched separately under the repository owner account, session 21379. Source remains 23c0cadd99e41923012d9ee4c591d9fd7807eddbdebea61c19786945405174ce; ledger 0 and M1 remain unaccepted.
