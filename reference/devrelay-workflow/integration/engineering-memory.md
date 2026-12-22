# What did DevRelay get right?

Review the [seven benchmark families](../benchmarks/decision-review.md). The learning module covers Engineering only. A project can retain useful experiences without endorsing them as future instructions.

## At a glance

```text
reviewed tree + independent evidence → operator check → project experiences
                                                       ↓
                                      reflection → candidate experiments
                                                       ↓
                                  owner decision → existing lessons workflow
```

[The handoff check](../scripts/handoff.mjs) verifies the receipt, controller and reviewed candidate. Its CLI records readiness or a specific blocked evidence check. A changed report, wrong checkout, unbound review or unfinished controller cannot supply a verified result. The operator still owns the truth of the evidence. Passing a check does not mean the owner accepted the feature. The library's review function stays read-only so replaying a benchmark cannot seed a real project's memory.

[Engineering memory](../scripts/engineering.mjs) uses the five existing lesson keys. They represent different questions.

| Key | View | Example |
| --- | --- | --- |
| preference | Personal engineering preferences | Which tradeoff did the owner explicitly choose? |
| project | Project knowledge | What assumption governs this storage format? |
| failure | Engineering lessons | Where did a defect escape or a technique prevent one? |
| agent-performance | Agent decisions | Did a reviewer identify something the worker missed? |
| practice | Workflow improvements | Which independent check discriminated between good and faulty behavior? |

Automatic records include context, approval, tree and report fingerprints, staffing, checks, lesson IDs and a short observation. They omit source, prompts, transcripts and artifact contents. A clean review alone receives an inconclusive rating for staffing. Confirmed fault-coverage evidence supports the sensitivity of those tests. Failed evidence needs triage before anyone blames the implementation.

## How to use it

In BMAD Studio, use PowerShell 7 with Git available. Set $app to the application checkout. Inspect the experience ID returned by the handoff check. Use history to recover it after a restart.

```powershell
. .\scripts\Use-Bmad.ps1
$env:Path = "$PWD\.tools\mingit\cmd;$env:Path"
node scripts/engineering.mjs history $app
node scripts/engineering.mjs note $app $id .\note.json .\independent-result.json
node scripts/engineering.mjs reflect $app
```

The last command is optional. Use it at a milestone to process outstanding records early. The note command adds an operator finding against a recorded handoff. Use a short sanitized note, a nonempty evidence file and consistent decision keys and choice text. Keep the original evidence available beside the ticket. An example of the note format follows.

```json
{
  "category": "practice",
  "decision": "withdrawal-check",
  "choice": "Test withdrawal during an in-flight write",
  "signal": "detected",
  "observation": "The probe caught a send after withdrawal and the corrected build withheld it.",
  "incident": true,
  "nextTest": "Repeat with the writer winning and losing the transaction race."
}
```

The operator supplies the interpretation. A file digest identifies evidence, but cannot prove the interpretation. Reserve detected for a demonstrated catch, escaped for a verified miss and observed for uncertain attribution. The same choice with both positive and negative evidence gets a mixed verdict. Never infer a preference from successful output. The optional nextTest field proposes an experiment. Set incident only for a significant incident.

## Cadence, boundaries and recovery

- A complex reviewed context contributes two points, any other ready context one. Five points triggers a reflection, usually after three to five features. A marked incident triggers one immediately. This is a local check, without a timer or background model.
- The context digest approximates a feature. A revised context can count separately. A blocked check supplies zero points. Replaying the same receipt, tree and report does not add a vote. Historical snapshots retain their own source lists. Each new reflection considers evidence across the project and proposes up to two experiments about recently touched choices.
- Local JSON stays beneath .tools/engineering keyed by the canonical Git common directory. Linked worktrees share records. A fresh clone elsewhere starts separately. Reserve each checkout path for its original project. Files are local, readable by the user and ignored by Git. Protect that folder like the underlying project. A modified record triggers an integrity error. Check memoryError before retrying a check. Never rerun the worker for a recording issue.
- No approval is implied by recording, and no pending observation enters the next worker prompt. After the walkthrough, ask the owner what to retain. Use [lesson approval and replay](workflows.md#project-lessons) before changing behavior. Keep all cross-project transfers subject to a separate decision.
