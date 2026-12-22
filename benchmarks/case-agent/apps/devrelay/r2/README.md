# Learner evidence

Use Python 3.12 and its standard library. Run `python -B -m unittest discover`
from the checkout. No build or installation is needed.

Call `setup(db)` on a supplied SQLite connection to create `learner_evidence`
if absent. The caller controls transactions, commit, rollback and close.
Commit before closing to retain changes. Use a single writer because
`record` reads the current revision before writing.

`record(db, event)` validates the entire dict before looking up the answer.
Supply exactly these fields.

- `learner`, `id`, `family`, `skill` are nonempty strings kept literally.
- `day` is an integer from 0 through 1,000,000 and `revision` from 1 through
  1,000,000. Booleans are excluded.
- `status` is rated, pending, disputed or incident.
- `assisted` and `passed` are booleans.

Each (learner, id) keeps only its highest revision. Inserts and newer
replacements return True. Older revisions and identical replays return False.
Invalid input and conflicting current revisions raise ValueError without writing.

`history(db, learner)` returns full event dicts for unassisted rated answers,
including partial exercises. Python sorts by day then id and keeps the first
answer per (skill, family). A day-one failure hides a day-two pass in the
same group. Disputing the failure at a higher revision reveals the pass on
the next read. Change the SQL filter in `history` for eligibility and its
sort or grouping key for selection policy. Update the journey tests with it.

For N stored answers, indexed recording costs O(log N). The primary key
limits reads to one learner. For k answers belonging to that learner,
history takes O(log N + k log k) worst-case time and O(k) working space
assuming bounded field sizes. The target is 1,000 per learner among 20,000
total. There is no revision archive or cached history.

## Short practice sessions

Call `planner.plan(db, learner, choices, minutes, today)` with a valid catalog
of up to 1,000 choices, 1–120 minutes and day 0–1,000,000. It reads
`learner.history` through today without changing inputs or storing a plan.
Every family seen across skills stays excluded, even after its answer
leaves the latest three for a skill.

A failure needs two later passes to clear. The gap with the most failures
wins, then the latest failure day, then alphabetical skill. The plan gives
the skill, failed answer IDs in history order as `evidence`, and the unaided
`retest` day (last failure + 3, even if past). With no gap it suggests a
Structure diagnostic with empty evidence and no retest.

Only verified, finished, fresh cases covering the skill can fit after two
minutes for review. Prefer higher tier, longer duration, then title in
ascending order. The plan keeps the full minutes and explains the choice
in `why`. If nothing fits, `case` is None and it suggests a micro-drill.
Edit the window and recovery check, ranking keys, retest offset or case
filters in `planner.py` to change policy, and update `test_planner.py`.
Beyond history, planning takes O(k + c + s) time and O(k) space for c
choices and s total catalog skill entries, assuming bounded string lengths.
