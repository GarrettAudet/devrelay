"""Choose one practice activity from the learner's current evidence."""

from collections import defaultdict

from learner import history


def _focus(by_skill):
    gaps = {}
    for skill, observations in by_skill.items():
        window = observations[-3:]
        failures = [event for event in window if not event["passed"]]
        if failures and not all(event["passed"] for event in window[-2:]):
            gaps[skill] = failures

    if not gaps:
        return "Structure", []

    def priority(skill):
        failures = gaps[skill]
        return -len(failures), -failures[-1]["day"], skill

    skill = min(gaps, key=priority)
    return skill, gaps[skill]


def _choose_case(choices, skill, seen, minutes):
    eligible = (
        choice for choice in choices
        if choice["verified"] and not choice["unfinished"]
        and choice["family"] not in seen
        and choice["minutes"] <= minutes - 2
        and skill in choice["skills"]
    )
    return min(eligible, key=lambda c: (-c["tier"], -c["minutes"], c["case"]),
               default=None)


def plan(db, learner, choices, minutes, today):
    by_skill = defaultdict(list)
    seen = set()
    for event in history(db, learner):
        if event["day"] <= today:
            by_skill[event["skill"]].append(event)
            seen.add(event["family"])

    skill, failures = _focus(by_skill)
    choice = _choose_case(choices, skill, seen, minutes)
    if failures:
        retest = failures[-1]["day"] + 3
        why = f"Practice {skill}. You haven't passed twice since your last miss."
    else:
        retest = None
        why = f"No open gaps. Try a {skill} diagnostic to check your approach."
    if choice is None:
        why += f" No case fits. Try a targeted {skill} micro-drill."

    return {
        "skill": skill,
        "evidence": [event["id"] for event in failures],
        "case": choice["case"] if choice else None,
        "minutes": minutes,
        "retest": retest,
        "why": why,
    }
