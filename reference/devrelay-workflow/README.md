# DevRelay workflow used in the pilot

This reference captures the delivery path from BMAD Studio revision `9090d69817c366ccf1fca9394059c38e24ca4c26`. It is an archive for inspecting the [Case Agent comparison](../../benchmarks/case-agent/README.md). The [architecture outline](../../docs/architecture-and-pilot.md) shows how it relates to the root DevRelay runner.

- [Operating instructions](workflow-instructions.md) cover Questions, review, memory and owner decisions.
- [Delivery workflow](integration/workflows.md) and the [PowerShell launcher](scripts/Invoke-BmadChange.ps1) describe preview, execution and handoff.
- [Adaptive staffing](scripts/adaptive.mjs) selects planning and review roles. [Handoff checks](scripts/handoff.mjs) verify operator evidence against the submitted tree.
- [Evaluation guide](docs/evaluation.md) describes the independent operator's responsibilities.

The reference includes the integration scripts, skill definitions, BMAD helper sources and [BMAD license](BMAD-LICENSE.txt). It excludes installed tools, personal memory, live boards, private workspaces, other benchmarks and credentials. Some historical documentation links require a full BMAD Studio checkout. To reproduce the measured code checks, use the [offline replay](../../benchmarks/case-agent/replay.py) with Python 3.12. It requires no provider account.
