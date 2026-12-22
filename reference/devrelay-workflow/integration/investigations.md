# Targeted investigations and retained workloads

Use the normal BMAD Questions and preview. For each important design uncertainty, ask what must stay true, which realistic event could break it, and what an independent operator should observe in a normal and a challenging run. For a growing dataset ask how much old state accumulates relative to live work. Put the answers under the approved context directory. Keep hidden inputs outside the application.

## First choose the risk

- A specific unresolved question can replace general planning. Pass `-Investigation` with the path to a JSON array. Supported roles are architect, reliability and performance. Use one to six distinct IDs. Questions for the same role share one read-only call. The longest route retains its normal review obligations. With no investigation file the old staffing policy remains in effect.
- Where history accumulates, choose `-Risk retained-history` and `-ScaleBudget`. Include a fresh workload plus a retained workload with a unique `freshId` reference and a fixed `activeRows` count smaller than the small size. Sizes and measured metrics must match. Record the initial population, before the measured operations. Three trials at each size must satisfy the existing output, median and growth rules in each profile.
- The two options are independent. Use them together for changes where assumptions and load both matter. No automatic discovery of project-specific invariants is implied.

### Example

See the [actual questions](../benchmarks/access/questions.json) and [workloads](../benchmarks/access/mixed.json). For a new ticket in a clean application checkout, with answers next to the story, prepare a new context once.

```powershell
. .\scripts\Use-Bmad.ps1
$context = .\scripts\New-BmadContext.ps1 -Story $story -Reference $answers -Investigation $questions -Risk retained-history -ScaleBudget $limits
. .\scripts\Use-Bmad.ps1
$preview = .\scripts\Invoke-BmadChange.ps1 -Story $story -Workspace $app -Context $context
$preview | Format-List
```

Review questions, staffing and scale assumptions in the preview. Use the [normal delivery and acceptance instructions](README.md) for the approved digest. Rebuild the preview if an input changes.

## Independent evidence

The operator owns the checks and must run them outside the builder's control. For the new `assumption-probes` report item, hash a JSON artifact with exactly these fields, using actual observed results.

```json
{
  "approval": "<receipt approval>",
  "tree": "<reviewed tree>",
  "observations": [
    {"id":"superseded","control":"visible","challenge":"changed"},
    {"id":"history","control":"visible","challenge":"hidden"}
  ]
}
```

There must be one observation for every approved ID. An incorrect control invalidates the experiment. A failed challenge blocks readiness. Keep the operator's raw log alongside the report. Matching strings alone cannot prove that tests ran. The specialist note is never an approval.

For the existing `scalability` report, include numeric `activeRows` and `historyRows` on each paired trial. Fresh requires size and zero. Retained requires the approved active count and the remainder as history. Count real records, verify the output, and use the [scale guide](scalability.md) for the remaining fields. Keep measured work separate from setup, including warm-up. Document costs deliberately excluded by that boundary.
