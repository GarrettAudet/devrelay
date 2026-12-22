**I would inherit J, narrowly.** Both are credible implementations. J’s advantage is clearer separation of planning policies and stronger regression coverage.

| Area | J | K |
|---|---|---|
| Ownership | `learner.py` owns persistence and evidence. `planner.py` separates `_focus`, `_choose_case` and orchestration. | Same module boundary, but `planner.plan` owns every planning decision inline. |
| Clarity | `_focus` is compact, though its last-two-pass condition requires some reasoning. | `plan` explicitly counts passes since failure. `learner.history` uses an especially readable sort-and-`setdefault` approach. |
| Complexity | `history` groups before sorting, costing O(m + g log g) for m learner rows and g groups after lookup. | `history` sorts eligible rows first, O(m log m) worst case. Bounded deques simplify window management. Both meet the intended scale. |
| Extension | Replace `+ 3` in `plan` with a skill lookup. Another selection rule belongs in `_focus` or `_choose_case`. | Equally easy interval change. Another ranking criterion is straightforward, but broader selection changes increase responsibility inside `plan`. |

**Rollback is a tie.** Both `setup` and `record` leave transaction ownership with the caller. Both planners are read-only and independently removable without schema changes. Neither retains superseded revisions, as permitted.

**Tests favor J slightly.** `J/test_learner.py::test_move_and_dispute` exercises regrouping and restoration. `J/test_planner.py::test_same_day_recovery_and_relapse` distinguishes genuine Structure gaps from diagnostics. K has particularly good integration coverage in `test_twelve_minutes_after_reopen` and explicitly verifies unrelated-write rollback in `K/test_learner.py`.

**Contract assessment:** I found no concrete R1 or R2 violation by static inspection. Both use `INSERT OR REPLACE`, whose delete-and-insert semantics could complicate future foreign keys or triggers. That is a future risk, not a demonstrated current defect.

No candidate code was executed.