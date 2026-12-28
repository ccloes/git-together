"""Writes the 50-commit history for Quest 5. Called by play.sh. Spoilers inside!

    make-history.py          print one line per commit: author <TAB> message <TAB> step
    make-history.py STEP     apply that step to the files in the current folder
"""

import random
import sys
from pathlib import Path

GOOD = "    return round(100 * part / whole)\n"
BAD = "    return 100 * (part // whole)\n"

START = '''"""The ship's gauges.

    python3 gauges.py fuel 45 90
"""

import sys


def percent(part, whole):
    """How full is it, from 0 to 100?"""
    if whole == 0:
        return 0
''' + GOOD + '''

GAUGES = {
    "fuel": "Fuel",
}


def show(name, part, whole):
    return f"{GAUGES[name]}: {percent(part, whole)}%"


if __name__ == "__main__":
    print(show(sys.argv[1], int(sys.argv[2]), int(sys.argv[3])))
'''

ADD_GAUGES = """water oxygen battery ballast coolant steam biscuits coffee tea rope paint
lanterns charts soap limes flour salt sails candles blankets oil bandages""".split()
LOG = """Rain all day|Passed a lighthouse|Whale off the port side|Engine room is warm again|
Cook made soup|Fog until noon|Swapped the night watch|Cat found asleep in the sails|Radio check with shore|
Cleaned the deck|Two sails mended|Clear skies|Coffee is running low|Practiced the fire drill|Quiet night|
Painted the railing|Saw another ship|Strong wind from the west|Fixed the galley door|Turned north|
Fuel gauge looks odd, told Linus|Everyone well|Sighted land|Took on fresh water|Anchored for the night|Spring tide"""
CREW = ("Grace", "Linus", "Ada", "Ken", "Margaret")


def plan():
    fillers = [(f"Add the {name} gauge", f"gauge:{name}") for name in ADD_GAUGES]
    entries = [entry.strip() for entry in LOG.split("|")]
    fillers += [(f"Log: {entry[0].lower()}{entry[1:]}", f"log:{entry}") for entry in entries]
    random.shuffle(fillers)
    steps = [("Add a fuel gauge", "start")] + fillers
    steps.insert(random.randint(14, 42), ("Tidy percent(): whole numbers only", "bug"))
    assert len(steps) == 50, len(steps)
    return [(random.choice(CREW), message, step) for message, step in steps]


def apply(step):
    code, log = Path("gauges.py"), Path("log.md")
    kind, _, value = step.partition(":")
    if kind == "start":
        code.write_text(START)
    elif kind == "gauge":
        text = code.read_text()
        code.write_text(text.replace("GAUGES = {\n", f'GAUGES = {{\n    "{value}": "{value.capitalize()}",\n', 1))
    elif kind == "log":
        with log.open("a") as file:
            file.write(f"- {value}\n")
    elif kind == "bug":
        text = code.read_text()
        assert GOOD in text
        code.write_text(text.replace(GOOD, BAD))


if __name__ == "__main__":
    if len(sys.argv) > 1:
        apply(sys.argv[1])
    else:
        for row in plan():
            print("\t".join(row))
