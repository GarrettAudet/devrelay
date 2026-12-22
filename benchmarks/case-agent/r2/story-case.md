---
id: 2
type: story
title: "Choose a short adaptive practice session"
okrs: []
invariants: []
context: []
after: []
refined: true
hitl: false
risk: low
---

# Choose a short adaptive practice session

## Description

Synthetic Case Agent benchmark. The simulated owner decisions are fixed in decision.md. This release builds on the supplied checkout.

## Requirements

- **REQ-01 — Behavior:** The worker shall implement the public contract and examples in decision.md.
- **REQ-02 — Verification:** The worker shall add normal, boundary and failure tests and run python -B -m unittest discover.
- **REQ-03 — Handoff:** The worker shall document data flow, invariants, complexity, limits and how to change policy in README.md.

## Constraints

Add planner.py and test_planner.py. Update README.md. Preserve the entire release 1 implementation unchanged. Python 3.12 standard library only. Prefer simple readable code. Do not edit existing tests. No installations, network, commits, delegation or paths outside the workspace. Use disposable SQLite stores only. Keep the handoff brief.
