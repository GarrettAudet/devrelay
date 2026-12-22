import sqlite3
import tempfile
import unittest
from contextlib import closing

from learner import history, record, setup


def answer(**changes):
    return dict(learner="Lee", id="a", family="A", skill="math", day=1,
                revision=1, status="rated", assisted=False, passed=False) | changes


class LearnerTest(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        setup(self.db)

    def test_dispute_reveals_next_answer_after_reopen(self):
        first = answer()
        second = answer(id="b", day=2, passed=True)
        with tempfile.TemporaryDirectory(dir=".") as directory:
            path = directory + "/evidence.db"
            with closing(sqlite3.connect(path)) as db:
                setup(db)
                self.assertEqual(history(db, "Lee"), [])
                record(db, second)
                record(db, first)
                self.assertEqual(history(db, "Lee"), [first])
                self.assertIs(record(db, answer(revision=2, status="disputed")), True)
                db.commit()
            with closing(sqlite3.connect(path)) as db:
                setup(db)
                self.assertIs(record(db, first), False)
                self.assertEqual(history(db, "Lee"), [second])

    def test_revisions_and_conflict(self):
        original = answer(status="pending", assisted=True)
        corrected = answer(revision=4, family="B", skill="cost", day=0, passed=True)
        self.assertIs(record(self.db, original), True)
        self.assertIs(record(self.db, corrected), True)
        self.assertIs(record(self.db, corrected.copy()), False)
        self.assertIs(record(self.db, answer(revision=3)), False)
        with self.assertRaises(ValueError):
            record(self.db, corrected | {"passed": False})
        self.assertEqual(history(self.db, "Lee"), [corrected])

    def test_eligibility_ties_and_isolation(self):
        other = answer(learner=" Lee ")
        winner = answer(id="A")
        skill = answer(id="é", skill="Math")
        family = answer(id="0", family="A ", day=2)
        for event in [other, answer(), family, skill, winner, answer(id="1", assisted=True),
                      answer(id="2", status="pending"), answer(id="3", status="incident")]:
            record(self.db, event)
        self.assertEqual(history(self.db, "Lee"), [winner, skill, family])
        self.assertEqual(history(self.db, " Lee "), [other])

    def test_upper_bounds_and_literal_strings(self):
        event = answer(day=1_000_000, revision=1_000_000, id="a'b", family=" ")
        before = event.copy()
        record(self.db, event)
        self.assertEqual(event, before)
        result, = history(self.db, "Lee")
        self.assertEqual(result, before)
        self.assertIs(result["passed"], False)
        self.assertIs(result["assisted"], False)

    def test_validation_precedes_even_stale_replay(self):
        record(self.db, answer(revision=2))
        writes = self.db.total_changes
        invalid = [None, [], answer(extra=True)]
        for field in answer():
            missing = answer()
            del missing[field]
            invalid.extend([missing, answer(**{field: None})])
        for field in ("learner", "id", "family", "skill"):
            invalid.append(answer(**{field: ""}))
        invalid.extend([answer(day=-1), answer(day=True), answer(day=1.0),
                        answer(day=1_000_001), answer(revision=0), answer(revision=True),
                        answer(revision=1_000_001), answer(status=[]), answer(status="Rated"),
                        answer(assisted=0), answer(passed=1)])
        for event in invalid:
            with self.subTest(event=event), self.assertRaises(ValueError):
                record(self.db, event)
        self.assertEqual(self.db.total_changes, writes)

    def test_caller_can_roll_back_correction_and_unrelated_write(self):
        record(self.db, answer())
        self.db.commit()
        self.db.execute("CREATE TABLE attempts (id TEXT)")
        self.db.execute("INSERT INTO attempts VALUES ('temporary')")
        setup(self.db)
        record(self.db, answer(revision=2, assisted=True))
        self.assertEqual(history(self.db, "Lee"), [])
        self.db.rollback()
        self.assertEqual(history(self.db, "Lee"), [answer()])
        self.assertEqual(self.db.execute("SELECT * FROM attempts").fetchall(), [])
