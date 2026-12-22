# Independent evaluation

The builder tests their own code. An independent reviewer then checks the actual user outcome against the agreed criteria. For a small change, keep one short evidence table in the ticket. For high-risk work, add focused checks of storage, compatibility, permissions or agent decisions. No test count or reviewer score overrides a critical failure.

## Before implementation

- Record the user goal, a concrete example, what must stay unchanged and the conditions that block release. Include measurable limits where appropriate. Give each criterion an ID. Decide how it will be checked independently. Keep held-out inputs separate from the builder.
- Capture a known-good result and a deliberately broken case in a disposable fixture. Verify the grader accepts the good case and rejects the broken one. Record false positives and misses. A broken grader blocks a verdict.
- Use synthetic or authorized data, disposable accounts and simulated external effects for tests. Identify what needs real user approval.

## Exercise the candidate

1. Record the tested revision, clean or dirty status, environment, commands, fixtures and applicable model and prompt versions. Use a fresh evaluator with the approved requirements and runnable candidate. Avoid sharing the builder's verdict.
2. Run through the real interface. Compare visible output with actual state after reopening. Check a normal path, a boundary, a failure and a corrected retry. Test previous callers. For storage, check concurrent changes, partial failure, migrations and final rows. Verify that success messages agree with stored results and retries have no duplicate effects.
3. For agentic products, grade the customer task separately from software tests. Check grounding, tool selection, permissions, uncertainty and escalation. Include ambiguous, incomplete and conflicting inputs. Require confirmation for consequential actions. Test refusal to act when authorization is missing.
4. Prefer deterministic assertions on results. For judgments like usefulness, define a rubric and calibrate with reviewed examples. Allow "unknown". Inspect traces to diagnose failures. Distinguish product defects, setup failures and missing evidence.
5. For a commercial pilot, build toward 20–50 representative tasks from real use and failures. Repeat high-risk tasks with the same configuration. Report per-trial success and the fraction of tasks passing every repetition. Show sample size, escaped defects, interventions, latency and cost per successful task including retries. Agree on release thresholds before running. Keep a separate holdout for changes to the agent.

| Criterion | Expected outcome | Observed result and saved evidence | Pass, fail or unknown |
| --- | --- | --- | --- |
| Replace with ticket ID | Include resulting state | Command or reproducible steps and artifact link | Unknown |

## Repair and release

For each blocker, send the smallest reproducible example, expected and actual results, and affected criterion to the builder. Add a regression test that fails on the old version. Recheck the repair and prior passing behavior on the new revision. Preserve failed evidence. Default to two repair rounds for a defect. Stop sooner if the same failure repeats without progress. Escalate scope changes and unresolved conditions to the owner.

Block release for missing mandatory evidence, critical defects, permission violations, data loss or failed regressions. Mark untested behavior explicitly. A passing fixture demonstrates tested behavior only. Record the owner's decision separately. After launch, use incidents and customer feedback to update the regression suite.

## Public references

This project adapts [Anthropic's application harness experiments](https://www.anthropic.com/research/harness-design-long-running-apps) and [agent evaluation guidance](https://www.anthropic.com/research/demystifying-evals-for-ai-agents). The repair limit and owner gates are local workflow choices.
