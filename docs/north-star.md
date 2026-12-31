# DevRelay North Star

Help a developer turn an ambiguous request into a small, readable, tested change
that another engineer can explain, safely revise, and resume in a fresh chat.
Choose the simplest workflow that reliably gets that result.

**Product direction, December 2026.** This document guides design and evaluation.
The approved roadmap and release documentation govern what ships. The Desktop
small-feature workflow currently requires one independent reviewer and owner
acceptance. Making that review conditional is a proposal for evaluation.

## How a feature should feel

1. **Recover context.** Load the relevant approved project decisions, working
   preferences and prior mistakes. Show which rules apply and where they came
   from. A fresh chat should identify the current commit, completed work, open
   decisions and next action without repeating assignments or approvals.
2. **Ask Questions before coding.** Reuse settled answers. Press on ambiguous
   behavior, scope, failure cases and tradeoffs until the owner can recognize
   success in concrete examples. Turn the answers into a concise implementation
   brief with acceptance criteria and explicit exclusions.
3. **Choose the work and the people it needs.** Explain the choice using the
   change's risk, uncertainty and affected components. Give each specialist a
   distinct question to answer. Use separate worktrees for independent changes.
   Reassess the plan if a new dependency or risk emerges.
4. **Verify the result.** Reproduce the problem or write a failing example first
   when practical. Run the feature through its real entry point, check failure
   and recovery paths, and tie the results and required reviews to the exact
   commit the owner is asked to accept.
5. **Explain the change.** Give the owner a short walkthrough from user action
   to entry point, key functions, data or state changes, and visible result.
   Link the files, tests and accepted commit. Explain the design choice, known
   limits and where a future change belongs. Prefer straightforward code a
   maintainer can explain without opening an IDE.
6. **Learn with permission.** After the walkthrough, highlight any concrete
   lesson in plain language and ask, “Is there anything about how we worked
   that you want me to remember?” Save only approved lessons. Keep project
   decisions local and apply personal preferences across projects when requested.

## How much process does the change need?

| Decision | Small, familiar change | Standard feature | Complex or high-risk change |
| --- | --- | --- | --- |
| Questions | Resolve remaining ambiguity | Confirm scope, examples and edge cases | Challenge assumptions, failure modes and tradeoffs |
| Design | Reuse a known pattern | Map affected functions and interfaces | Compare alternatives and record the decision |
| Implementation | One direct coding pass | One focused worker | Parallelize independent work in isolated worktrees |
| Verification | Focused regression tests and a smoke check | Exercise the complete user flow | Test interactions, failure, recovery and compatibility |
| Review | One reviewer today. Evaluate risk-based review | One independent reviewer | Specialists review distinct risks in parallel |
| Handoff | Show the changed behavior and function | Trace the feature through the system | Map dependencies, decisions and operational limits |

A two-line authorization change deserves deeper scrutiny than a large mechanical
rename. For a classifier recall change, involve an ML engineer to define the
evaluation set and precision tradeoff, then have QA independently check the
result. Assign a persona only when its work can change a decision.

## How we decide whether DevRelay is better

Compare three approaches on the same starting commit, goal, available project
history and model settings. Record the actual agents used in each run.

- **Default Codex** gets one strong prompt and its ordinary tools.
- **Codex with delegation** gets the same prompt plus explicit independent review.
- **DevRelay** uses approved memory, Questions, task routing, verification and handoff.

Freeze expected behavior and scoring before dispatch. Give every approach the
same external assessment after submission. Record time to first submission and
time through owner acceptance, including retries and waits. Track human
interventions, tool and model cost, and the time spent waiting for decisions.

Use small tasks to catch regressions. Also test unclear requirements, changes
spanning modules, reuse of a past correction, independent parallel work, subtle
regressions, interrupted sessions and revisions to previously accepted features.
Check whether a fresh engineer can locate and explain the change.

**Target** — Reach acceptance in at most 75% of default Codex's elapsed time
on representative paired trials. Preserve correctness, regression detection,
readability, architectural fit and handoff quality in every case. Report each
case alongside the aggregate. Promote a routing or staffing change only after
repeated trials justify it. Change one workflow component at a time.

The December 2026 pilot illustrates why the comparison matters. Both approaches
passed 45 behavior checks and detected 12 seeded regressions. DevRelay took
8m 58s through acceptance against 5m 06s for the comparison workflow. Both
used a worker and an independent reviewer. Those results establish a baseline
for explicit delegation. A default Codex comparison is still needed.

## Keep improving

After a few related features or one substantial change, spend 5–10 minutes
reviewing failures, repeated corrections and time lost. Check internal evidence
and relevant external practices from engineering write-ups, GitHub, Reddit and
X. Pick one improvement worth testing, or record that none is warranted. Bring
proposed changes to working preferences back to the owner.

## Design references

- [Anthropic's Feature Dev plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/feature-dev) shows how to structure discovery, Questions, design alternatives and specialist review.
- [Harness design for long-running apps](https://www.anthropic.com/research/harness-design-long-running-apps) describes testing which parts of a workflow still earn their cost as models improve.
- [Demystifying evals for AI agents](https://www.anthropic.com/research/demystifying-evals-for-ai-agents) explains how to detect saturated tests and diagnose failures from execution records.
