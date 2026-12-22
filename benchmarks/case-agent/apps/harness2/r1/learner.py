"""Additive learner evidence beside the interviewer's existing SQLite tables."""

_TEXT = ("learner", "id", "family", "skill")
_FIELDS = (*_TEXT, "day", "revision", "status", "assisted", "passed")
_STATUSES = ("rated", "pending", "disputed", "incident")
_SELECT = """
    SELECT learner, id, family, skill, day, revision, status, assisted, passed
    FROM learner_evidence WHERE learner = ?
"""


def setup(db):
    db.execute("""
        CREATE TABLE IF NOT EXISTS learner_evidence (
            learner TEXT NOT NULL,
            id TEXT NOT NULL,
            family TEXT NOT NULL,
            skill TEXT NOT NULL,
            day INTEGER NOT NULL,
            revision INTEGER NOT NULL,
            status TEXT NOT NULL,
            assisted INTEGER NOT NULL,
            passed INTEGER NOT NULL,
            PRIMARY KEY (learner, id)
        ) WITHOUT ROWID
    """)


def _validate(event):
    if not isinstance(event, dict) or event.keys() != set(_FIELDS):
        raise ValueError("Expected exactly the learner event fields")
    for key in _TEXT:
        if type(event[key]) is not str or not event[key]:
            raise ValueError(f"{key} must be a nonempty string")
    for key, minimum in (("day", 0), ("revision", 1)):
        if type(event[key]) is not int or not minimum <= event[key] <= 1_000_000:
            raise ValueError(f"Invalid {key}")
    if type(event["status"]) is not str or event["status"] not in _STATUSES:
        raise ValueError("Invalid status")
    for key in ("assisted", "passed"):
        if type(event[key]) is not bool:
            raise ValueError(f"{key} must be a boolean")


def _decode(row):
    event = dict(zip(_FIELDS, row, strict=True))
    event["assisted"] = bool(event["assisted"])
    event["passed"] = bool(event["passed"])
    return event


def record(db, event):
    _validate(event)
    key = (event["learner"], event["id"])
    row = db.execute(_SELECT + " AND id = ?", key).fetchone()
    if row is not None:
        current = _decode(row)
        if event["revision"] < current["revision"] or event == current:
            return False
        if event["revision"] == current["revision"]:
            raise ValueError("Conflicting events at the same revision")

    db.execute("""
        INSERT OR REPLACE INTO learner_evidence
            (learner, id, family, skill, day, revision, status, assisted, passed)
        VALUES (:learner, :id, :family, :skill, :day, :revision, :status, :assisted, :passed)
    """, event)
    return True


def history(db, learner):
    rows = db.execute(_SELECT + " AND status = 'rated' AND assisted = 0", (learner,))
    earliest = {}
    for row in rows:
        event = _decode(row)
        group = (event["skill"], event["family"])
        order = (event["day"], event["id"])
        if group not in earliest or order < earliest[group][0]:
            earliest[group] = (order, event)
    return [event for _, event in sorted(earliest.values())]
