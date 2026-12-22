---
name: diagnose
description: Diagnose a failing system, reproduce the incident and verify a minimal repair.
---

1. Read the approved expectations and related lessons. Establish what failed, a known good case and what must stay unchanged. Separate missing facts from assumptions.
2. Before editing, run the smallest representative input. Record the command, expected output and actual observation. A passing existing suite alone cannot disprove an incident.
3. Trace data from source through each relevant stage to its destination. Compare intermediate counts, keys, values or state. Test competing explanations against the first divergence. Trace again after each repair so an upstream symptom cannot hide another cause.
4. Make the smallest justified correction. Add focused tests which fail on the original program. Reuse the same input for before and after measurements. Preserve unrelated public behavior.
5. In the project handoff, map symptom to stage, cause, evidence and regression test. Report remaining uncertainty. Propose broadly useful lessons separately for owner approval.
6. Acceptance reviewer independently replays the failure and a neighboring case. Code reviewer checks that the change addresses the demonstrated cause and avoids unnecessary complexity. Separate speculative concerns from reproducible blockers.
