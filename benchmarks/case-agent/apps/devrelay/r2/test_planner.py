import sqlite3
import tempfile
import unittest
from contextlib import closing
from copy import deepcopy

import learner
from planner import plan


def choice(title, **changes):
    return dict(case=title, family=title, skills=["Math"], tier=2, minutes=10,
                verified=True, unfinished=False) | changes


class PlannerTest(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        learner.setup(self.db)

    def record(self, answer_id, day, passed=False, skill="Math", **changes):
        event = dict(learner="Lee", id=answer_id, family=answer_id, skill=skill,
                     day=day, revision=1, status="rated", assisted=False, passed=passed)
        learner.record(self.db, event | changes)

    def test_twelve_minutes_after_reopen(self):
        self.record("miss", 4)
        self.record("pass", 6, True)
        self.record("future", 7, True)
        choices = [choice("Outline", tier=3, skills=["Structure"]),
                   choice("Numbers", family="future", extra=True)]
        original = deepcopy(choices)
        with tempfile.TemporaryDirectory(dir=".") as directory:
            path = directory + "/practice.db"
            self.db.commit()
            with closing(sqlite3.connect(path)) as store:
                self.db.backup(store)
            with closing(sqlite3.connect(path)) as db:
                db.execute("PRAGMA query_only = ON")
                result = plan(db, "Lee", choices, 12, 6)
                self.assertEqual(result, dict(skill="Math", evidence=["miss"],
                                              case="Numbers", minutes=12, retest=7,
                                              why=result["why"]))
                self.assertIn("Math", result["why"])
                self.assertEqual(plan(db, "Lee", choices, 12, 7)["case"], "Outline")
        self.assertEqual(choices, original)

    def test_gap_ranking_and_window(self):
        self.record("old", 0)
        self.record("z", 1)
        self.record("b", 2)
        self.record("a", 2, True)
        self.record("c", 3, skill="Cost")
        self.record("d", 1, skill="Data")
        self.record("e", 1, skill="Data")
        result = plan(self.db, "Lee", [], 120, 1_000_000)
        self.assertEqual(result["evidence"], ["z", "b"])
        self.assertEqual(result["retest"], 5)
        self.record("f", 2, skill="Data", passed=True)
        self.record("e", 2, skill="Data", revision=2)
        self.assertEqual(plan(self.db, "Lee", [], 12, 3)["skill"], "Data")

    def test_case_filters_and_ranking(self):
        for day in range(4):
            self.record(str(day), day, True, "Cost")
        self.record("miss", 4)
        self.record("A", 4, assisted=True)
        choices = [choice("0", tier=3), choice("miss", tier=3),
                   choice("Long", tier=3, minutes=11),
                   choice("Draft", tier=3, unfinished=True),
                   choice("Unknown", tier=3, verified=False)]
        result = plan(self.db, "Lee", choices, 12, 4)
        self.assertIsNone(result["case"])
        self.assertIn("micro-drill", result["why"].lower())
        choices.extend([choice("B", minutes=9), choice("C", minutes=8),
                        choice("D", tier=1), choice("A", minutes=9)])
        self.assertEqual(plan(self.db, "Lee", choices, 12, 4)["case"], "A")

    def test_one_minute_diagnostic(self):
        choices = [choice("Quick", skills=["Structure"], minutes=1)]
        result = plan(self.db, "Lee", choices, 1, 0)
        self.assertEqual(result["skill"], "Structure")
        self.assertEqual(result["evidence"], [])
        self.assertIsNone(result["retest"])
        self.assertIsNone(result["case"])
        self.assertIn("diagnostic", result["why"].lower())
        self.assertIn("Structure", result["why"])
