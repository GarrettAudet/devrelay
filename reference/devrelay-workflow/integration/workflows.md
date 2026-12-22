# Choose the work and prove the result

Use the existing [BMAD handoff](README.md). The launcher reads the ticket title, loads only the matching instructions and displays the route, lesson IDs and required checks before execution. The operator can set `-Workflow` when preparing a context. A changed route or selected practice changes the preview. Confirm that the selected route matches the actual goal.

| Route | Example ticket title | Extra evidence |
| --- | --- | --- |
| `diagnose` | Diagnose incorrect usage totals | `diagnostic-replay` |
| `optimize` | Reduce latency for the daily export | `performance-comparison` |
| `review` | Review the migration | `review-evidence` |
| `feature` | Add an export | `user-journey` |

[Routing](../scripts/workflow.mjs) uses English title patterns in priority order, first review, then optimization, then diagnosis. Other titles default to feature work. Use an explicit route for ambiguous or non-English titles. The existing risk controls still apply independently. The ticket also determines staffing. Check both decisions in the preview. Review mode instructs the worker to leave the checkout untouched and rejects a dirty tree at the gate. It does not change the underlying sandbox permissions.

## Staffing and review

[Competing architecture proposals](designs.md) add three read-only calls before implementation on eligible feature tickets. Use `-CompareDesigns` to select this explicitly. Review the recorded decision and revisit trigger alongside the implementation.

When the worker’s tests could miss a costly rule and an independent reference exists, consider [verification challenges](challenges.md). Agree on the valid input range and pin the reference before preview. Keep this optional. A fresh reviewer supplies cases, and the operator checks the results independently. Use `-Challenge` during context creation. This adds a read-only review after the normal route and a required `diverse-review` check.

The confirmed story still owns the answers to Questions. Review the proposed team, checkout, risks and required evidence before execution. Use an unquoted BMAD risk value and record dependencies in the story. [Staffing logic](../scripts/adaptive.mjs) applies conservative defaults.

| Scope | Dispatch | Additional limit |
| --- | --- | --- |
| Trivial | Direct Codex plus operator checks | Low-risk feature title starting with Docs, Documentation or Typo. One README.md or docs/*.md file only. |
| Small | Codex worker then one separate read-only reviewer | Low-risk feature, no listed dependencies or specialists. At most three changed files. |
| Medium | Read-only architect, then Zeroshot worker and both reviewers | Default for uncertain scope and other workflows |
| Complex | Parallel architecture and reliability investigations, then Zeroshot worker and both reviewers | High or critical risk, explicit risk controls or flagged wording such as migration or concurrent |

An explicit [investigation file](investigations.md) selects the complex route with only the named specialists. During Questions ask which design assumption could invalidate the feature and what observation would disprove it. Use a normal control and a challenging case. For applications with retained records, include the retained-history risk and confirm the fresh and aged populations. Keep the existing route when neither applies.

An empty dependency list must be explicit for either short route. The heuristics cannot discover all risks. Record real risks during Questions and flag an undersized route before approval. A scope failure requires a new decision. All routes still require operator evidence, including independent review and tests. Lightweight routes use the pinned Codex CLI directly. The two longer routes retain Zeroshot repair and review. Planner notes are bounded suggestions. Neither a note nor a worker can remove a check.

The launcher reserves the approval once. Inspect the original receipt directory on resume. Short routes have local-run.json and candidate.json. Longer routes have plans.json, planned-input.json, native events and verdicts. A failed attempt remains reserved. Resolve the failure and confirm a revised preview before retrying.

## Diagnose a pipeline

> Diagnose this pipeline with BMAD. Read the incident and recent approved practices. Ask only what remains unclear about expected output, safe inputs, permitted changes and recovery. Show the affected stages. Reproduce the failure and preserve a healthy case. Verify the smallest repair against the original inputs, then show the cause, regression tests and remaining risks.

The [diagnostic skill](skills/diagnose/SKILL.md) is loaded on the diagnosis route. Before release, have a separate operator replay the incident. Keep the original input, expected output and changed behavior reproducible. If an incident cannot be reproduced, report that gap. Never invent a successful replay. For a read-only assessment choose review.

## Project lessons

After each handoff, follow [Engineering memory](engineering-memory.md) to inspect the project’s decision history. Look for useful catches, missed cases and inconclusive attribution. Keep these observations separate from the lesson folder.

Create a dedicated lessons directory below the context folder. Pass its path to `New-BmadContext.ps1 -LessonFolder` during preparation. No directory means no retrieval. Files are local to this context. Other projects need a separate decision. Do not put raw credentials, customer data or full transcripts in a practice.

1. After the walkthrough ask which way of working the owner wants to keep. Record a proposed lesson with an ID, route, matching words, symptom, cause, fix, evidence reference and proposed practice. See the [synthetic example](../benchmarks/pipeline/board/lessons/inventory-replay.json).
2. Use the commands below to store a candidate and see groups of repeated practices. The input JSON lives outside the lesson directory. Use a new lowercase ID for a revision.
3. Inspect the exact saved practice and digest. Run the approval command only after the owner explicitly accepts that version. This flag records the local operator's confirmation. It does not authenticate the owner.
4. Preview again. Only approved practices with exact word matches in the story and the same workflow qualify. The three highest match counts win. Ties use filename order. Every selected practice enters the task with its ID. Private observations and pending items stay outside the prompt.

```powershell
. .\scripts\Use-Bmad.ps1
$folder = '.\_bmad-output\lessons'
New-Item -ItemType Directory -Force $folder | Out-Null
$hash = node scripts/lessons.mjs capture $folder .\proposal.json
node scripts/lessons.mjs suggest $folder
# Only after the owner approves the saved version, using the ID from proposal.json
$id = (Get-Content .\proposal.json -Raw | ConvertFrom-Json).id
node scripts/lessons.mjs approve $folder $id $hash --owner-confirmed
```

[Suggestion](../scripts/lessons.mjs) groups identical practice text in a workflow with at least two distinct evidence references. It proposes IDs for human review. No rule or cross-project memory is created automatically. A changed approved file blocks preparation. To retire it, remove its approval marker in a reviewed change and retain the historical candidate.

## Qualify a failure-derived rule

For an observation, optionally set category to preference, project, failure, practice or agent-performance. The manual approval path above still handles ordinary guidance. A failure-derived rule has an additional test before activation. The first supported rule requires each confirmed cause to have a test that distinguishes a broken implementation from a clean one.

1. Gather independent historical outcomes as a JSON array with unique id, defective and passed fields. Both flags are booleans. Include a clean control. Run `node scripts/lessons.mjs propose FOLDER ID HISTORY.json TERM` with one or more matching words. A missed defect creates a candidate.
2. Inspect the proposal. Only after explicit owner consent use the existing approve command. This creates a pending marker. It cannot influence the next ticket yet.
3. Rerun the same cases with stronger tests. Use `node scripts/lessons.mjs replay FOLDER ID REPORT.json` with the exact proposal digest in lesson and the same ordered cases with id, defective, before and after pass flags. Missing gains, missed defects, false alarms or changed history block activation. See [an executable synthetic replay](../benchmarks/warehouse/qualify.mjs).
4. On a matching diagnosis, include the same unique id in each diagnostic replay row and the corresponding fault-coverage evidence. The latter uses `{"control":true,"defects":[{"id":"gap","detected":true}]}`. Prove each result with a separate faulty variant and a clean reference. The gate checks the whole ID set. The operator is responsible for the correctness and completeness of the experiments.

This tests a verification practice on historical cases. It cannot attribute a model's quality to a sentence in a prompt. Nothing is learned across projects without separate permission.

## Evidence formats

Use the existing operator report. Supply a nonempty JSON array as the evidence file for the extra route check. Each item must satisfy the corresponding example below. These examples illustrate shape only. Never submit them as real test results.

- `diagnostic-replay` uses `{"stage":"reader","cause":"discarded last row","input":"fixture A","before":"1","expected":"2","after":"2"}`. Use strings for comparable observations. Before must differ and after must match. [Trial evidence](../benchmarks/pipeline/results/diagnostic-replay.json) records six cases.
- `user-journey` uses `{"journey":"create and reopen","success":true,"failureHandled":true}`.
- `performance-comparison` uses `{"input":"same batch","metric":"p95 ms","direction":"lower","before":50,"after":35,"sameOutput":true}`. Use lower or higher as appropriate.
- `review-evidence` uses `{"scope":"reader","command":"node --test","observation":"12 tests passed"}`.

The gate checks structure, hashes and these conditions. The independent operator must still establish that the observations are truthful, cover the whole ticket and come from the reviewed tree. The new check applies to newly prepared tickets. Existing receipts keep their recorded requirements.
