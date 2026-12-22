import sqlite3
import unittest

class HistoryTest(unittest.TestCase):
    def test_existing_history(self):
        db = sqlite3.connect(":memory:")
        db.execute("CREATE TABLE attempts(id TEXT PRIMARY KEY, state TEXT)")
        db.execute("INSERT INTO attempts VALUES ('a', 'original')")
        from learner import setup
        setup(db)
        self.assertEqual(db.execute("SELECT * FROM attempts").fetchall(), [('a', 'original')])
        db.close()
