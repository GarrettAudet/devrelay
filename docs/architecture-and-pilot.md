# DevRelay architecture and Case Agent pilot

This branch preserves a development snapshot. Two codebases use the DevRelay name. The root contains the deterministic runner. The [Case Agent pilot](../benchmarks/case-agent/README.md) exercised the separate [BMAD Studio workflow](../reference/devrelay-workflow/README.md). The benchmark supports a choice between two implementations of a coaching feature. It cannot rank every DevRelay capability.

## Runner in this repository

```mermaid
flowchart TD
  P[Project memory and approved context] --> R[Requirements and overview]
  R --> A[Discovery when needed and architecture]
  A --> C[Contracts or approved exemption]
  C --> D[Work breakdown and dependency graph]
  D --> S[Specialist assignment]
  S --> E[Execute ready work]
  E --> V[Verify and integrate]
  V -->|More work ready| E
  V -->|All work complete| T[System verification]
  T --> B[Business acceptance]
```

Each planning step produces a candidate. The corresponding approval gate controls progression. The graph records dependencies and provenance alongside the workflow. It has no approval authority.

| Concern | Code and role |
|---|---|
| Prior decisions | [ProjectMemory](project-memory.md) supplies approved context for the task. New observations remain candidates until approved. |
| Contracts | [Core and module exports](../src/index.mjs) expose typed handoffs. Core resolves the operation and checks the pinned chain before executing it. |
| Orchestration | [Desktop orchestration](../src/desktop-orchestration.mjs) and the [coordinator](../src/desktop-execution-coordinator.mjs) connect planning, isolated work, verification and recovery. Desktop operates the agents. |
| Restart | The [local host](desktop-local-host.md) stores evidence in SQLite and content-addressed files. [Checkpoints](../src/local-host-checkpoints.mjs) bind prior results to their exact invocation. |
| Quality | [Quality policy](quality-continuity.md) records required evidence. Human acceptance stays separate from tests and model review. |

The diagram describes the intended lifecycle. See [current status](../CURRENT_STATUS.md) for what is implemented and verified. The [Zeroshot Desktop bridge](../tools/zeroshot-desktop-bridge/README.md) is experimental. The local runtime reconciliation materials include generator scripts and diagnostic evidence. The generated prepared inputs and architecture draft contain absolute workstation paths and are excluded from this public snapshot.

## What the benchmark ran

```mermaid
flowchart TD
  Q[Identical synthetic brief and decisions] --> D[BMAD Studio DevRelay]
  Q --> H[Harness² with Codex transport]
  D --> D1[Architect, worker and two reviewers]
  D1 --> D2[Planner worker and focused reviewer]
  H --> H1[Baseline, two alternatives, composition and reflection]
  H1 --> H2[Same procedure on its own first release]
  D2 --> X[Independent tests and name-blind review]
  H2 --> X
```

Each workflow carried its own SQLite module into the second release. The operator withheld the scores from the builders. The [workflow router](../reference/devrelay-workflow/scripts/adaptive.mjs) selected medium staffing for persistence and the short route for planning. The [Harness² adapter](../benchmarks/case-agent/run-h2.py) ran the upstream scheduler at k=1. The composed final was the sole eligible result.

The review rules differed. DevRelay's read-only reviewer rejected release 2 because its file-backed tests needed a writable scratch directory. Operator testing verified the unchanged submission separately. Harness² required Windows recovery and retries. The [reconciliation](../benchmarks/case-agent/results/reconciliation.json) records a successful offline reconstruction. Neither result constitutes owner acceptance.

## How the coaching feature works

1. `learner.record` validates a scored answer and stores the newest revision for its learner and answer ID. The caller owns commit and rollback.
2. `learner.history` ignores assisted, disputed, pending and invalidated answers. It chooses the first eligible answer per skill and exercise family. Corrections can restore a previously excluded answer.
3. `planner.plan` considers three recent observations per skill, finds unresolved weaknesses, filters out repeated or unsuitable exercises and reserves two minutes for review.
4. The result contains a skill, the evidence IDs, an exercise or fallback drill, a reason and a retest date. A future integration must schedule that retest and measure unaided performance.

**Where to make changes.** For the preferred [Harness² submission](../benchmarks/case-agent/apps/harness2/r2/planner.py), change skill priorities in `_focus`, exercise eligibility in `_choose_case` and retest timing in `plan`. Preserve [DevRelay's restart coverage](../benchmarks/case-agent/apps/devrelay/r2/test_planner.py) and [rollback checks](../benchmarks/case-agent/apps/devrelay/r2/test_learner.py).

## Decision

Harness² had a small edge in modularity and regression detection on this application. Both submissions passed every held-out check. DevRelay used less peak Python memory when all exercise families were distinct. Harness² used much less when practice repeated. [Results and replay](../benchmarks/case-agent/README.md) explain the workload, counterexamples and limitations.

For the next product experiment, keep Questions, explicit requirements, independent verification and owner acceptance. Evaluate Harness² for implementation inside those boundaries. This combination remains a proposal. The pilot did not run an integrated hybrid, the production voice interface or a learning-outcome trial.
