---
name: devrelay
description: Use the user's BMAD Studio and Zeroshot workflow when they invoke /DevRelay or explicitly ask DevRelay to plan, resume, implement, diagnose, optimize or review the current project. Do not activate for ordinary coding questions or maintenance of the legacy DevRelay runner.
---

# DevRelay

The target is the project open in this chat. Capture its absolute root before changing locations. If there is no clear target or goal, ask for the missing detail. A bare invocation in a project resumes the current ticket if unambiguous. Start with a read-only status check. Never treat the command itself as execution approval.

The harness is the separate local checkout at `$env:USERPROFILE\Documents\ChatGPT\BMAD-Studio`. Read its AGENTS.md, integration/README.md and integration/workflows.md for operating instructions. Respect the target's own project instructions. Do not switch the harness branch or run the legacy Desktop plugin. If the harness or access is missing, identify the missing capability and continue only with feasible planning.

1. Inspect the target's Git status, architecture, decisions, active ticket and relevant project-approved lessons. Use only a matching board with verified target identity. Keep new BMAD boards in a separate per-project folder under the harness's _bmad-output and record the project root. Do not import unrelated boards or memory. Check existing receipts before repeating work. Report verified progress, open decisions and the next action in plain English.
2. Start with Questions in rounds of up to three. Resolve the goal, exclusions, success and failure examples, data and side effects, rollback and scale. For load-sensitive work, agree on representative volumes, correctness invariants, growth and absolute resource limits before coding. For pipeline repair also follow prompts/diagnose.md in the harness. For read-only requests respect that boundary.
3. Show the simplest design, module and function flow, state ownership, tradeoffs and ordered features. Reuse confirmed decisions. Confirm material changes with the owner. Use BMAD's ticket as the plan. Prefer simple, readable code.
4. From the harness root prefix each PowerShell helper with `. .\scripts\Use-Bmad.ps1` and restore the original location afterward. Use New-BmadContext.ps1 and preview Invoke-BmadChange.ps1 against the target's clean isolated Git checkout. Show the scope, staffing, selected lessons, checks and risks. Only execute the exact authorized preview. Never overwrite dirty work, silently send private inputs or publish changes.
5. Verify independent evidence against the reviewed tree, including applicable workload budgets. Use the documented handoff check. Report actual checks, gaps, the exact candidate and where future changes belong. Ask for acceptance. Then ask which concrete practice, if any, to remember. Use approval and replay rules for proposed lessons. Share percentage updates during longer work.
