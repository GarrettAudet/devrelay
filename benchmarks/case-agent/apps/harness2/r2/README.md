# Learner evidence

Call `setup(db)` on a standard SQLite connection. It creates only
`learner_evidence` if absent. The caller controls transactions, commits,
rollbacks and closing. Commit changes before reopening the database.

`record(db, event)` validates the entire dictionary before looking up
(learner, id). With one writer, the read and replacement retain only the
highest revision. Inserts and corrections return True. Stale events and
exact replays return False. Invalid input and conflicting current revisions
raise ValueError without writing. Strings are preserved and SQLite integer
flags are converted back to booleans on read.

`history(db, learner)` filters current rows to unassisted rated answers.
A single answer counts. Each (skill, family) contributes its minimum
(day, id), regardless of whether it passed. Sorting these winners in Python
gives chronological order with literal id tie breaks. Rebuilding groups
on every read lets corrections move answers or reveal a runner-up.

## Cost and limits

For N total rows, recording costs O(log N). SQLite's query plan uses a
primary key search by learner. The WITHOUT ROWID table holds full rows
in key order, so locating the range costs O(log N) and scanning its m
rows costs O(m). For g eligible groups, grouping takes expected O(m)
time and sorting takes O(g log g) time, with O(g) working space.
These bounds assume bounded field lengths. The target is 1,000 rows per
learner among 20,000 total. There is no revision archive or concurrent
writer coordination.

## Changing policy

Edit `_validate` and `_STATUSES` for accepted inputs, `record` for revision
rules, and the filter, group key or order in `history` for evidence policy.
History changes apply immediately to stored current rows. Update
`test_learner.py` and run `python -B -m unittest discover`.

## Short practice sessions

`planner.plan(db, learner, choices, minutes, today)` reads `history` through
today without changing the catalog or transaction. Every eligible family
is excluded across skills. Only the last three answers per skill count
toward a gap. Two passes after the last miss close it. More misses win,
then a more recent miss, then the alphabetically first skill. Failed IDs
stay in history order. The unaided retest is three days after the last
miss, even if overdue. With no gap, Structure is diagnostic.

Verified, finished cases must cover the skill and leave two minutes for
review. Higher tier wins, then longer duration, then smallest title.
Without a fit, the reason suggests a micro-drill. The returned minutes
always include review. Change gap selection in `_focus`, case rules in
`_choose_case`, and the cutoff or retest interval in `plan`.

Assume valid days 0–1,000,000, budgets 1–120 minutes and up to 1,000
choices at the scale above. Beyond history, expected time is O(g + c + s)
for c choices with s total skill entries, with O(g) extra space.
