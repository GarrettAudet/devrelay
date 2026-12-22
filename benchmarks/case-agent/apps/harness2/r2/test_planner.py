from copy import deepcopy
import sqlite3
import unittest

from learner import record, setup
from planner import plan


def case(title, skill="Math", **changes):
    return dict(case=title, family="family-" + title, skills=[skill], tier=2,
                minutes=10, verified=True, unfinished=False) | changes


class PlannerTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        setup(self.db)

    def add(self, answer, day, skill="Math", passed=False, **changes):
        record(self.db, dict(learner="Lee", id=answer, family="topic-" + answer,
                             day=day, skill=skill, passed=passed, revision=1,
                             status="rated", assisted=False) | changes)

    def test_one_pass_and_read_only(self):
        self.add("miss", 4)
        self.add("pass", 6, passed=True)
        self.add("later", 7, passed=True, family="family-Drill")
        choices = [case("Outline", "Structure", tier=3), case("Drill", notes=[1])]
        before = deepcopy(choices)
        self.db.execute("PRAGMA query_only = ON")
        result = plan(self.db, "Lee", choices, 12, 6)
        self.assertTrue(self.db.in_transaction)
        self.assertEqual(choices, before)
        self.assertIn("Math", result["why"])
        self.assertEqual(result, dict(skill="Math", evidence=["miss"], case="Drill",
                                      minutes=12, retest=7, why=result["why"]))

    def test_old_family_across_skills(self):
        for day in range(4):
            self.add(str(day), day, "Charts", passed=True)
        self.add("miss", 4)
        high = case("Advanced", tier=3, family="topic-0")
        for family, winner in [("topic-0", "Basic"), ("fresh", "Advanced")]:
            choices = [high | dict(family=family), case("Basic")]
            result = plan(self.db, "Lee", choices, 12, 10)
            self.assertEqual(result["case"], winner)
            self.assertEqual(result["evidence"], ["miss"])
            self.assertEqual(result["retest"], 7)

    def test_same_day_recovery_and_relapse(self):
        choices = [case("Outline", "Structure")]
        for learner, outcomes in [("A", [False, True, True]), ("B", [True, True, False])]:
            for answer, passed in zip(["2", "11", "1"], reversed(outcomes)):
                self.add(answer, 0, "Structure", passed, learner=learner)
            result = plan(self.db, learner, choices, 12, 0)
            self.assertEqual(result["case"], "Outline")
            self.assertEqual(result["skill"], "Structure")
            self.assertIn("Structure", result["why"])
            self.assertEqual(result["evidence"], [] if learner == "A" else ["2"])
            self.assertEqual(result["retest"], None if learner == "A" else 3)
            self.assertIn("diagnostic" if learner == "A" else "miss", result["why"])

    def test_window_and_gap_priority(self):
        self.add("old", 0, "Zoom")
        self.add("z", 1, "Zoom")
        self.add("a", 2, "Zoom")
        self.add("ok", 3, "Zoom", passed=True)
        self.add("recent", 5, "Beta")
        result = plan(self.db, "Lee", [], 12, 5)
        self.assertEqual(result["evidence"], ["z", "a"])
        self.assertEqual(result["retest"], 5)
        self.add("second", 6, "Beta")
        self.assertEqual(plan(self.db, "Lee", [], 12, 6)["skill"], "Beta")
        self.add("first", 4, "Alpha")
        self.add("last", 6, "Alpha")
        self.assertEqual(plan(self.db, "Lee", [], 12, 6)["skill"], "Alpha")

    def test_filters_and_case_order(self):
        self.add("miss", 1_000_000)
        blocked = [case("Long", minutes=11), case("Draft", unfinished=True),
                   case("Unknown", verified=False), case("Repeat", family="topic-miss")]
        result = plan(self.db, "Lee", blocked, 12, 1_000_000)
        self.assertIsNone(result["case"])
        self.assertIn("micro-drill", result["why"])
        self.assertEqual(result["retest"], 1_000_003)
        choices = [case("Z", minutes=9), case("B", minutes=9, skills=["Art", "Math"]),
                   case("A", minutes=8), case("C", tier=1)]
        self.assertEqual(plan(self.db, "Lee", choices, 12, 1_000_000)["case"], "B")

    def test_empty_history_and_minimum_budget(self):
        choices = [case("Quick", "Structure", minutes=1)]
        result = plan(self.db, "Lee", choices, 1, 0)
        self.assertIsNone(result["case"])
        self.assertIn("diagnostic", result["why"])
        self.assertIn("micro-drill", result["why"])
        self.assertEqual(plan(self.db, "Lee", choices, 3, 0)["case"], "Quick")
