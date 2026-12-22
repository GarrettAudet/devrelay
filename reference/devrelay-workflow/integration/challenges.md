# Independent verification challenges

Use this optional step for deterministic APIs with a trusted independent reference and a bounded JSON input space. Good candidates include pricing, scheduling, conversion rules and event reduction. Keep the normal review route for tasks without a credible reference.

## Before implementation

1. Agree the public contract, valid input limits, error handling, equality rules and reference ownership in Questions. Confirm that sharing the submitted code with an extra read-only Codex call is appropriate. The extra call is explicit in the preview.
2. Independently validate the reference on known clean examples and deliberate faults. Freeze its bytes outside the worker checkout. Do not include the reference, challenge specification or hidden fixtures among the worker's references.
3. Put a small JSON specification beneath the context directory. Set `count` from 1 to 12, `format` to the data contract and `referenceSha256` to the lowercase SHA-256 of the independently trusted artifact. Encode decimals and unsafe integers as strings using the agreed format. See the [packing example](../benchmarks/packing/challenge-spec.json).
4. Prepare a new context once, then inspect the preview. The extra cases are deliberately excluded from the worker task. The specification changes the approval digest and the required evidence.

```powershell
. .\scripts\Use-Bmad.ps1
$context = .\scripts\New-BmadContext.ps1 -Story $story -Reference $answers -Challenge $spec
. .\scripts\Use-Bmad.ps1
$preview = .\scripts\Invoke-BmadChange.ps1 -Story $story -Workspace $app -Context $context
$preview | Format-List
```

Use the [normal approved execution](README.md) after inspection. A fresh read-only reviewer sees the ticket, submitted code and tests. It looks for uncovered distinctions and proposes data inputs. It cannot authorize the implementation or supply its own expected answers. This leaves ordinary small-ticket review or the larger controller workflow in place.

## Operator checks

The handoff folder contains the reservation, raw `challenge.txt`, and `challenge.json` bound to the reviewed tree. Inspect every gap and validate the data against the public input domain. Recompute the reference digest, then use separate copies of each input against the reference and the candidate. Use an isolated runner appropriate to the project. Never execute reviewer strings or use them to form commands. Check mutation and error behavior when the contract requires it.

Add the usual hashed `diverse-review` result to the independent evidence report. Its UTF-8 artifact contains exactly the following fields, with real values and one row per case in the original order.

```json
{
  "approval": "<approved digest>",
  "tree": "<candidate digest>",
  "referenceSha256": "<verified reference digest>",
  "observations": [
    {"id":"split","input":[1,2],"expected":3,"actual":3}
  ]
}
```

The gate rejects changed or missing challenge evidence, duplicate IDs or inputs, extra fields, missing observations and differing results. A malformed challenge is an incomplete review. Inspect the original handoff. Do not rerun the builder merely to obtain a different verdict. Keep historical receipts intact. A revised scope needs a new preview.

**Limits.** The operator supplies both observed values and must verify that the reference is trustworthy and was run. The runner checks structure, bindings and equality. It cannot establish semantic diversity just from different inputs. Measure it using independent faults missed by the worker's tests and clean controls that must still pass. Keep raw outcomes, including any overlap and false alarms. The [packing study](../benchmarks/packing/README.md) demonstrates the procedure.
