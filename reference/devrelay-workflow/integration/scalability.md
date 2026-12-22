# Scalability budgets

During Questions, identify the operation that grows with load. Ask what gets larger, what the user can tolerate at peak, and which results must stay correct. Confirm the dataset, workload mix, environmental assumptions, timing boundaries, two sizes and limits in the ticket. Use a known baseline or an actual service target to justify them. Avoid applying the warehouse example to unrelated products.

For retained data, use [paired profiles](investigations.md). A fresh-only run can hide queries that slow down after thousands of corrections or completions.

## When a budget is required

For an optimization, the launcher requires a budget in addition to the existing before/after comparison. For a load-sensitive feature or repair, select the scale-sensitive risk. Include the budget even when the risk first becomes clear during diagnosis. Other stories can opt in. An existing approved receipt keeps its original checks. A real project still needs an independent operator to identify affected workloads.

Save a UTF-8 JSON array under the context directory. Each workload needs a unique lowercase ID, a description including correctness invariants, two increasing positive integer sizes and one or more limits. This example applies only to the synthetic warehouse.

```json
[
  {
    "id": "reserve",
    "workload": "Reserve a ten-unit lot per order. Replay the page and reopen the report. Verify cursor, lot count and balances.",
    "small": 200,
    "large": 800,
    "limits": {
      "elapsedMs": {"maxLarge": 1500, "maxGrowth": 6}
    }
  }
]
```

Use elapsedMs for elapsed milliseconds, peakMiB for peak memory in MiB or rowsRead for database rows read. Specify both limits for each metric. Measure only metrics the operator can reproduce. A zero baseline makes a growth ratio undefined. Use a positive baseline with sufficient measurement resolution.

From BMAD Studio with the story, decision file, budget and new context path prepared, use the same preview and approval process as for other tickets.

```powershell
. .\scripts\Use-Bmad.ps1
$context = .\scripts\New-BmadContext.ps1 -Story $story -Reference $decision -Risk scale-sensitive -ScaleBudget $budget -OutputPath $newContext
. .\scripts\Use-Bmad.ps1
$preview = .\scripts\Invoke-BmadChange.ps1 -Story $story -Workspace $app -Context $context
$preview | Format-List
```

Check the ScaleBudget field and the scalability evidence requirement. The context pins the file digest. A revision needs a fresh context and approval. Preserve any other risks, lessons and references.

## Independent measurement

Run a project-specific probe on the reviewed candidate. Use the same hardware, warm-up, state reset and measurement boundaries at each size. Keep the raw logs. Verify the agreed output on every trial. Supply a separate JSON evidence file with the approval from the preview, the exact tree from candidate.json and three observations at each size per workload. An example using the trial limits follows.

```json
{
  "approval": "<preview digest>",
  "tree": "<reviewed tree digest>",
  "runs": [
    {"id":"reserve","size":200,"trial":1,"correct":true,"elapsedMs":140},
    {"id":"reserve","size":200,"trial":2,"correct":true,"elapsedMs":141},
    {"id":"reserve","size":200,"trial":3,"correct":true,"elapsedMs":139},
    {"id":"reserve","size":800,"trial":1,"correct":true,"elapsedMs":760},
    {"id":"reserve","size":800,"trial":2,"correct":true,"elapsedMs":750},
    {"id":"reserve","size":800,"trial":3,"correct":true,"elapsedMs":780}
  ]
}
```

These numbers illustrate the format only. Include every budgeted metric on every row. Each must be finite and positive. Run the local calculation with `node scripts/scale-budget.mjs budgets.json measurements.json`. A nonzero exit means the evidence is invalid or a budget failed. The operator report must include a scalability row with this evidence file and its SHA-256. Run the [full reviewed candidate check](README.md#check-the-reviewed-candidate) to validate the approval, tree, hashes and other obligations.

The gate recomputes both medians from the three observations. It blocks if the large median exceeds maxLarge or the large median divided by the small median exceeds maxGrowth. A failed output check invalidates the entire sample. The operator must ensure the probe is representative and reports real results. This is a median check, not a tail latency guarantee.

## Reproduce the warehouse example

[The two example budgets](../benchmarks/warehouse/budgets.json) apply to existing synthetic repairs. Run `node benchmarks/warehouse/budget-check.mjs` to assess the original measurements, or add `--fresh` to rerun the workloads. These commands intentionally return exit code 1 when a limit is exceeded. The [historical](../benchmarks/warehouse/results/budget-historical.json) and [fresh](../benchmarks/warehouse/results/budget-fresh.json) reports are benchmark observations. They do not authorize a release. The regression suite verifies the expected rejection of all three allocation paths and acceptance of all three receipt controls.
