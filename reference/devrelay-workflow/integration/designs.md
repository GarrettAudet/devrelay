# Competing architecture proposals

Use this when a feature has at least two plausible ways to own state or apply a rule. During Questions, name the decision, one likely change, one concrete failure and what must stay compatible. Put these in the approved ticket or reference. A short feature with an obvious implementation can keep its normal path.

In a fresh Codex chat, try this request.

> /DevRelay Compare competing designs for [feature]. Consider [likely change]. Show where each rule lives and how I would revise it. Keep the current scope, require independent tests and tell me when to revisit the chosen design.

## Run it

During [context preparation](README.md), use a new output path and include `-CompareDesigns` when creating the context. Inspect the preview before execution. This sends the ticket and the application context to three additional read-only Codex calls. The second designer sees the first proposal. The selector sees both. Use the same provider and data permissions as the rest of the project.

```powershell
. .\scripts\Use-Bmad.ps1
$context = .\scripts\New-BmadContext.ps1 -Story $story -Reference $answers -CompareDesigns -OutputPath $newPath
. .\scripts\Use-Bmad.ps1
$preview = .\scripts\Invoke-BmadChange.ps1 -Story $story -Workspace $app -Context $context
$preview | Format-List
```

Confirm `CompareDesigns` is true and `DesignMethod` is `contrast-v2`. Review the staffing, evidence and approved task. The preview shows the common ticket. The recommendation is generated during execution. Use the [normal execution and evidence procedure](README.md) with the exact approval digest. The switch applies to feature tickets above trivial scope. The ordinary reviewers, specialist investigations, scope checks and any selected [verification challenges](challenges.md) still apply.

## What to inspect

1. [Preparation](../scripts/handoff.mjs) binds the comparison and method to the approval. Leave the switch off to use the existing workflow.
2. [Design comparison](../scripts/designs.mjs) writes a one-time reservation and asks for a minimal design. The second designer must change an important decision, such as where state lives or when rules run. Each names a drawback and a distinguishing test. A separate selector can block the comparison. A tie on credible designs favors the simpler approach.
3. [Dispatch](../scripts/adaptive.mjs) gives the worker the recommendation and rationale. The approved ticket remains authoritative. The ordinary independent reviewer evaluates the delivered code against that ticket. The gate checks the decision against the raw proposals, selection and dispatch record. It cannot prove that the design was wise or followed.
4. Open `design.json` beside the receipt. Inspect `options`, `choice.difference`, `choice.reason`, `choice.cost` and `choice.revisit`. Trace those claims to the delivered functions and tests. Explain any deviations before acceptance. An advisory recommendation cannot authorize changes to the product contract or sensitive data boundaries.

When proposals coincide or neither fits, inspect `selection.txt` and the two drafts. Stop and resolve the actual decision. Never discard the failed receipt or repeat an assignment simply to change its outcome. Revised inputs require a new preview. Historical completed comparisons remain reviewable. Disabling the option on future tickets restores ordinary planning.

See the [workshop benchmark](../benchmarks/seating/README.md) for measured changes across three releases, including a blocked comparison.
