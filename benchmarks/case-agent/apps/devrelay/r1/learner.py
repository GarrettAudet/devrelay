"""Additive learner evidence beside the interviewer's existing SQLite tables."""

_FIELDS = ("learner", "id", "family", "skill", "day", "revision", "status", "assisted", "passed")
_COLUMNS = ", ".join(_FIELDS)


def setup(db):
    db.execute("""
        CREATE TABLE IF NOT EXISTS learner_evidence (
            learner TEXT NOT NULL, id TEXT NOT NULL,
            family TEXT NOT NULL, skill TEXT NOT NULL,
            day INTEGER NOT NULL, revision INTEGER NOT NULL,
            status TEXT NOT NULL, assisted INTEGER NOT NULL, passed INTEGER NOT NULL,
            PRIMARY KEY (learner, id)
        )
    """)


def _validate(event):
    if not isinstance(event, dict) or event.keys() != set(_FIELDS):
        raise ValueError("Expected exactly the learner event fields")
    for field in ("learner", "id", "family", "skill"):
        if not isinstance(event[field], str) or not event[field]:
            raise ValueError(f"Expected nonempty {field}")
    for field, minimum in (("day", 0), ("revision", 1)):
        value = event[field]
        if type(value) is not int or not minimum <= value <= 1_000_000:
            raise ValueError(f"Invalid {field}")
    status = event["status"]
    if not isinstance(status, str) or status not in ("rated", "pending", "disputed", "incident"):
        raise ValueError("Invalid status")
    for field in ("assisted", "passed"):
        if type(event[field]) is not bool:
            raise ValueError(f"Expected boolean {field}")


def _event(row):
    event = dict(zip(_FIELDS, row))
    event["assisted"] = bool(event["assisted"])
    event["passed"] = bool(event["passed"])
    return event


def record(db, event):
    """Store a new answer or a newer correction. Return whether it changed."""
    _validate(event)
    row = db.execute(
        f"SELECT {_COLUMNS} FROM learner_evidence WHERE learner = ? AND id = ?",
        (event["learner"], event["id"]),
    ).fetchone()
    if row is not None:
        current = _event(row)
        if event["revision"] < current["revision"] or event == current:
            return False
        if event["revision"] == current["revision"]:
            raise ValueError("Conflicting answers at the same revision")

    db.execute(
        f"INSERT OR REPLACE INTO learner_evidence ({_COLUMNS}) "
        "VALUES (:learner, :id, :family, :skill, :day, :revision, :status, :assisted, :passed)",
        event,
    )
    return True


def history(db, learner):
    """Return the earliest eligible answer per skill and family in day/id order."""
    rows = db.execute(
        f"SELECT {_COLUMNS} FROM learner_evidence "
        "WHERE learner = ? AND status = 'rated' AND assisted = 0",
        (learner,),
    )
    answers = sorted(map(_event, rows), key=lambda e: (e["day"], e["id"]))
    first = {}
    for answer in answers:
        first.setdefault((answer["skill"], answer["family"]), answer)
    return list(first.values())
