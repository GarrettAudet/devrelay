"""Choose a practice session without changing learner evidence."""

from collections import deque

from learner import history


def plan(db, learner, choices, minutes, today):
    windows = {}
    seen = set()
    for answer in history(db, learner):
        if answer["day"] > today:
            break
        seen.add(answer["family"])
        windows.setdefault(answer["skill"], deque(maxlen=3)).append(answer)

    gaps = {}
    for skill, window in windows.items():
        failures = []
        later_passes = 0
        for answer in window:
            if answer["passed"]:
                later_passes += 1
            else:
                failures.append(answer)
                later_passes = 0
        if failures and later_passes < 2:
            gaps[skill] = failures

    if gaps:
        skill = min(gaps, key=lambda s: (-len(gaps[s]), -gaps[s][-1]["day"], s))
        evidence = [answer["id"] for answer in gaps[skill]]
        retest = gaps[skill][-1]["day"] + 3
        why = f"Practice {skill} because you have fewer than two passes since your last miss."
    else:
        skill = "Structure"
        evidence = []
        retest = None
        why = "Try a Structure diagnostic because no recent gap needs practice."

    eligible = (
        choice for choice in choices
        if choice["verified"] and not choice["unfinished"]
        and skill in choice["skills"] and choice["family"] not in seen
        and choice["minutes"] <= minutes - 2
    )
    best = min(eligible, key=lambda c: (-c["tier"], -c["minutes"], c["case"]), default=None)
    if best is None:
        why += f" No case fits. Try a targeted {skill} micro-drill."

    return dict(skill=skill, evidence=evidence, case=best["case"] if best else None,
                minutes=minutes, retest=retest, why=why)
