# yes/no prompt version of the Restaurant Expert System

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
    from pyswip import Atom, Prolog, registerForeign
except Exception:
    print(
        "PySWIP import failed.\n"
        "Install with:\n"
        "  python3 -m pip install pyswip\n"
        "Also make sure PYSWIP_SWIPL_HOME points to .../lib/swipl"
    )
    raise

# --------------------------------------------------
# 3) Globals and helpers
# --------------------------------------------------
KB_FILE = Path(__file__).with_name("restaurant_kb_ask.pl")

chosen_values = {}

ATTR_LABELS = {
    "cuisine": "cuisine",
    "budget": "budget",
    "distance": "distance",
    "dietary": "dietary",
    "meal_type": "meal type",
    "dining_mode": "dining mode",
    "spice": "spice",
    "group_size": "group size",
    "vibe": "vibe",
    "open_now": "open now",
}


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


def pretty_name(pl, rest_atom):
    q = list(pl.query(f"display_name({rest_atom}, Name)."))
    if q:
        return _to_str(q[0]["Name"])
    return str(rest_atom)


def reset_answers(pl):
    chosen_values.clear()
    list(pl.query("retractall(known(_,_,_))"))


def normalize_yes_no(raw):
    value = raw.strip().lower()

    if value in {"y", "yes"}:
        return "yes"
    if value in {"n", "no"}:
        return "no"

    return None


def prompt_yes_no(attr, val):
    label = ATTR_LABELS.get(attr, attr)

    while True:
        raw = input(f"{label} = {val}? [y/n]: ")
        answer = normalize_yes_no(raw)
        if answer is not None:
            return answer

        print("Please answer y or n.")


# --------------------------------------------------
# 4) Foreign predicate: read_py/3
# --------------------------------------------------
def read_py(a, v, y):
    attr = _to_str(a)
    val = _to_str(v)

    selected = chosen_values.get(attr)
    if selected is not None:
        answer = "yes" if selected == val else "no"
        y.unify(Atom(answer))
        return True

    answer = prompt_yes_no(attr, val)
    if answer == "yes":
        chosen_values[attr] = val

    y.unify(Atom(answer))
    return True


try:
    registerForeign(read_py, arity=3)
except Exception:
    pass


# --------------------------------------------------
# 5) Run one recommendation
# --------------------------------------------------
def run_once(pl):
    reset_answers(pl)
    print("\nAnswer y/n prompts to get recommended restaurants.")
    print("Once you answer yes for an attribute, later values for that attribute are skipped.\n")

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
# 6) Main
# --------------------------------------------------
def main():
    print("Restaurant Expert System - Yes/No Prompts")
    print("----------------------------------------")
    print("SWI home:", os.environ.get("PYSWIP_SWIPL_HOME", "<not set>"))

    pl = build_engine()

    while True:
        run_once(pl)
        again = input("\nRun another query? [Y/N]: ").strip().lower()
        if again != "y":
            break


if __name__ == "__main__":
    main()
