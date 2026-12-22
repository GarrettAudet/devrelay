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
