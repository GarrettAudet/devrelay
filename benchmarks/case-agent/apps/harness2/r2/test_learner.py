import sqlite3
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from learner import history, record, setup


def answer(**changes):
    event = dict(learner="Lee", id="a", family="A", skill="math", day=1,
                 revision=1, status="rated", assisted=False, passed=False)
    return event | changes


class EvidenceTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        setup(self.db)

    def assert_event(self, actual, expected):
        self.assertEqual(actual, expected)
        for key in expected:
            self.assertIs(type(actual[key]), type(expected[key]))

    def submit(self, event, expected=True):
        before = event.copy()
        writes = self.db.total_changes
        if expected is ValueError:
            with self.assertRaises(ValueError):
                record(self.db, event)
        else:
            self.assertIs(record(self.db, event), expected)
        self.assert_event(event, before)
        if expected is not True:
            self.assertEqual(self.db.total_changes, writes)

    def check_history(self, *expected, learner="Lee"):
        actual = history(self.db, learner)
        self.assertEqual(actual, list(expected))
        for item, wanted in zip(actual, expected):
            self.assert_event(item, wanted)

    def test_move_and_dispute(self):
        for field in ("family", "skill"):
            with self.subTest(field=field):
                first = answer(learner=field)
                later = answer(learner=field, id="b", day=2, passed=True)
                other = answer(learner=field, id="c", day=3, **{field: "B"})
                for event in (other, later, first):
                    self.submit(event)
                self.check_history(first, other, learner=field)
                moved = first | {field: "B", "revision": 2}
                self.submit(moved)
                self.check_history(moved, later, learner=field)
                disputed = moved | dict(status="disputed", revision=3)
                self.submit(disputed)
                self.check_history(later, other, learner=field)
                self.submit(disputed, False)

    def test_revisions_and_eligibility(self):
        self.check_history()
        self.submit(answer())
        self.check_history(answer())
        for revision, change in enumerate((dict(assisted=True), dict(status="pending"),
                                           dict(status="incident")), 2):
            self.submit(answer(revision=revision, **change))
            self.check_history()
        latest = answer(day=1_000_000, revision=1_000_000, passed=True)
        self.submit(latest)
        self.submit(latest, False)
        self.submit(answer(revision=5), False)
        self.submit(latest | dict(passed=False), ValueError)
        self.check_history(latest)

    def test_literal_keys_ties_and_isolation(self):
        other = answer(learner="lee")
        self.submit(other)
        early = answer(id="z", day=0, family=" ")
        winner = answer(id=" A'", skill="math ")
        last = answer(id="\u03bb", family="a")
        for event in (last, early, winner, answer(id="Z", skill="math ")):
            self.submit(event)
        self.check_history(early, winner, last)
        self.check_history(other, learner="lee")

    def test_invalid_events(self):
        self.submit(answer(revision=2))
        for invalid in (None, [], "event"):
            with self.assertRaises(ValueError):
                record(self.db, invalid)
        self.submit(answer(extra=True), ValueError)
        for field in answer():
            missing = answer()
            del missing[field]
            self.submit(missing, ValueError)
        bad = dict.fromkeys(("learner", "id", "family", "skill"), ("", None, 1))
        bad.update(day=(-1, 1000001, False, 1.0, "1"),
                   revision=(0, 1000001, True, 1.0, "1"),
                   status=("Rated", "", [], None), assisted=(0, None), passed=(1, "yes"))
        for field, values in bad.items():
            for value in values:
                with self.subTest(field=field, value=value):
                    self.submit(answer(**{field: value}), ValueError)
        self.check_history(answer(revision=2))

    def test_transaction_and_reopen(self):
        with TemporaryDirectory(dir=".") as directory:
            path = Path(directory) / "test.sqlite"
            db = sqlite3.connect(path)
            try:
                setup(db)
                record(db, answer())
                db.commit()
                db.execute("BEGIN")
                setup(db)
                record(db, answer(revision=2, passed=True))
                setup(db)
                db.rollback()
            finally:
                db.close()
            db = sqlite3.connect(path)
            try:
                setup(db)
                self.assertEqual(history(db, "Lee"), [answer()])
            finally:
                db.close()
