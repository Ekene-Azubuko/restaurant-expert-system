# menu-based version of the Restaurant Expert System

import os
import sys
import subprocess
from pathlib import Path

# --------------------------------------------------
# 1) Ensure PySwip can find SWI-Prolog
# --------------------------------------------------
if "PYSWIP_SWIPL_HOME" not in os.environ:
    try:
        prefix = (
            subprocess.check_output(["brew", "--prefix", "swi-prolog"]).decode().strip()
        )
        candidate = Path(prefix) / "lib" / "swipl"
        if candidate.exists():
            os.environ["PYSWIP_SWIPL_HOME"] = str(candidate)
    except Exception:
        pass

# --------------------------------------------------
# 2) Imports
# --------------------------------------------------
try:
    from pyswip import Prolog, registerForeign, Atom
except Exception:
    print(
        "PySWIP import failed.\n"
        "Install with:\n"
        "  pip install pyswip==0.3.2\n"
        "Also make sure PYSWIP_SWIPL_HOME points to .../lib/swipl"
    )
    raise

# --------------------------------------------------
# 3) Globals and helpers
# --------------------------------------------------
KB_FILE = Path(__file__).with_name("restaurant_kb_ask.pl")
answers = {}
DOMAINS = {}

ATTRS = [
    "cuisine",
    "budget",
    "distance",
    "dietary",
    "meal_type",
    "dining_mode",
    "spice",
    "group_size",
    "vibe",
    "open_now",
]


def _to_str(x):
    return x.decode() if isinstance(x, (bytes, bytearray)) else str(x)


def ensure_kb_exists():
    if not KB_FILE.exists():
        print(f"Knowledge base not found: {KB_FILE}")
        sys.exit(1)


def build_engine():
    ensure_kb_exists()
    pl = Prolog()
    pl.consult(str(KB_FILE))
    return pl


def preload_domains(pl):
    DOMAINS.clear()
    for attr in ATTRS:
        res = list(pl.query(f"domain({attr}, L)."))
        if not res:
            DOMAINS[attr] = []
            continue
        DOMAINS[attr] = [_to_str(v) for v in res[0]["L"]]


def pretty_name(pl, rest_atom):
    q = list(pl.query(f"display_name({rest_atom}, Name)."))
    if q:
        return _to_str(q[0]["Name"])
    return str(rest_atom)


def reset_answers(pl):
    answers.clear()
    list(pl.query("retractall(known(_,_,_))"))


# --------------------------------------------------
# 4) Numbered menus
# --------------------------------------------------
PRETTY_QUESTIONS = {
    "cuisine": "What kind of food would you like today?",
    "budget": "How much are you comfortable spending?",
    "distance": "How far are you willing to go from the residence hall?",
    "dietary": "Do you have any dietary restrictions I should keep in mind?",
    "meal_type": "What kind of meal are you looking for right now?",
    "dining_mode": "How would you like to get your food?",
    "spice": "How spicy do you want your food to be?",
    "group_size": "Are you eating alone or with a group?",
    "vibe": "What kind of atmosphere are you looking for?",
    "open_now": "Should I only consider places that are open right now?",
}


def _prompt_numbered_single(attr):
    options = DOMAINS.get(attr, [])
    if not options:
        return input(f"\n{attr} = ").strip()

    print(f"\n{PRETTY_QUESTIONS.get(attr, attr)}")
    for i, opt in enumerate(options, 1):
        print(f"  {i}. {opt}")

    while True:
        raw = input(f"{attr} = ").strip()
        try:
            idx = int(raw)
            if 1 <= idx <= len(options):
                return options[idx - 1]
        except Exception:
            pass
        print(f"Please enter a number 1..{len(options)}")


# --------------------------------------------------
# 5) Foreign predicate: read_py/3
# --------------------------------------------------
def read_py(a, v, y):
    attr = _to_str(a)
    val = _to_str(v)

    if attr in answers:
        yn = "yes" if answers[attr] == val else "no"
        y.unify(Atom(yn))
        return True

    answers[attr] = _prompt_numbered_single(attr)
    yn = "yes" if answers[attr] == val else "no"

    y.unify(Atom(yn))
    return True


try:
    registerForeign(read_py, arity=3)
except Exception:
    pass


# --------------------------------------------------
# 6) Run one recommendation
# --------------------------------------------------
def run_once(pl):
    reset_answers(pl)
    print("\nAnswer the askables to get recommended restaurants.\n")

    solutions = list(pl.query("recommend(Restaurant)."))
    if solutions:
        seen = set()
        print("\nRecommended restaurants (exact matches):")
        for s in solutions:
            r = s["Restaurant"]
            if r in seen:
                continue
            seen.add(r)
            print(" -", pretty_name(pl, r))
    else:
        print("\nNo exact match for that combination of constraints.")
        print("Tip: try relaxing distance, spice, vibe, or open-now preference.")


# --------------------------------------------------
# 7) Main
# --------------------------------------------------
def main():
    print("Restaurant Expert System - Numbered Menus")
    print("----------------------------------------")
    print("SWI home:", os.environ.get("PYSWIP_SWIPL_HOME", "<not set>"))

    pl = build_engine()
    preload_domains(pl)

    while True:
        run_once(pl)
        again = input("\nRun another query? [Y/N]: ").strip().lower()
        if again != "y":
            break


if __name__ == "__main__":
    main()
