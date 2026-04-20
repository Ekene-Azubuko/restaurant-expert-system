"""Numbered-menu front-end for the Restaurant Expert System.

Wraps the ask/known Prolog KB (restaurant_kb_ask.pl) behind a numbered CLI.
For each askable, the user sees a numbered list of domain values and picks
one. PySwip bridges Python and Prolog through the read_py/3 foreign
predicate registered at module import time.
"""

import os
import subprocess
import sys
from pathlib import Path


def _resolve_swi_prolog_home():
    """Point PYSWIP_SWIPL_HOME at the Homebrew swipl library if unset."""
    if "PYSWIP_SWIPL_HOME" in os.environ:
        return
    try:
        brew_cmd = ["brew", "--prefix", "swi-prolog"]
        brew_prefix = subprocess.check_output(brew_cmd).decode().strip()
        swipl_lib = Path(brew_prefix) / "lib" / "swipl"
        if swipl_lib.exists():
            os.environ["PYSWIP_SWIPL_HOME"] = str(swipl_lib)
    except Exception:
        pass


_resolve_swi_prolog_home()

try:
    from pyswip import Prolog, registerForeign, Atom
except Exception:
    print(
        "PySwip import failed.\n"
        "Install with:\n"
        "  pip install pyswip==0.3.2\n"
        "Also make sure PYSWIP_SWIPL_HOME points to .../lib/swipl"
    )
    raise


KNOWLEDGE_BASE_PATH = Path(__file__).with_name("restaurant_kb_ask.pl")

ASKABLE_ATTRIBUTES = [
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

QUESTION_PROMPTS = {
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


def _to_plain_str(value):
    """Decode bytes or stringify atoms so UI code sees plain str."""
    if isinstance(value, (bytes, bytearray)):
        return value.decode()
    return str(value)


class MenuSession:
    """Numbered-menu session over the ask/known Prolog KB."""

    def __init__(self, prolog_engine):
        """Wire the session to a live Prolog engine."""
        self._prolog = prolog_engine
        self._domains = {}
        self._answers = {}
        self._load_domains()

    def _load_domains(self):
        """Pull the domain/2 facts once so menus can render without re-querying."""
        self._domains.clear()
        for attribute in ASKABLE_ATTRIBUTES:
            results = list(self._prolog.query(f"domain({attribute}, L)."))
            if not results:
                self._domains[attribute] = []
                continue
            self._domains[attribute] = [
                _to_plain_str(value) for value in results[0]["L"]
            ]

    @property
    def answers(self):
        """Expose the collected answers dict for the read_py foreign predicate."""
        return self._answers

    def prompt_for(self, attribute):
        """Show a numbered menu for one askable and return the chosen value."""
        options = self._domains.get(attribute, [])
        if not options:
            return input(f"\n{attribute} = ").strip()

        print(f"\n{QUESTION_PROMPTS.get(attribute, attribute)}")
        for index, option in enumerate(options, 1):
            print(f"  {index}. {option}")

        while True:
            raw_input_value = input(f"{attribute} = ").strip()
            try:
                choice_index = int(raw_input_value)
                if 1 <= choice_index <= len(options):
                    return options[choice_index - 1]
            except Exception:
                pass
            print(f"Please enter a number 1..{len(options)}")

    def reset(self):
        """Clear the per-run answers and wipe known/3 facts in Prolog."""
        self._answers.clear()
        list(self._prolog.query("retractall(known(_,_,_))"))

    def pretty_name(self, restaurant_atom):
        """Resolve a Prolog restaurant atom to its human-friendly display name."""
        results = list(self._prolog.query(f"display_name({restaurant_atom}, Name)."))
        if results:
            return _to_plain_str(results[0]["Name"])
        return str(restaurant_atom)

    def run_once(self):
        """Drive one recommendation round and print exact matches to stdout."""
        self.reset()
        print("\nAnswer the askables to get recommended restaurants.\n")

        solutions = list(self._prolog.query("recommend(Restaurant)."))
        if not solutions:
            print("\nNo exact match for that combination of constraints.")
            print("Tip: try relaxing distance, spice, vibe, or open-now preference.")
            return

        seen_restaurants = set()
        print("\nRecommended restaurants (exact matches):")
        for solution in solutions:
            restaurant_atom = solution["Restaurant"]
            if restaurant_atom in seen_restaurants:
                continue
            seen_restaurants.add(restaurant_atom)
            print(" -", self.pretty_name(restaurant_atom))


# Module-level pointer used by read_py/3 so the foreign predicate can reach
# the active MenuSession without re-registering at every run_once call.
ACTIVE_SESSION = None


def read_py(attribute_atom, value_atom, answer_atom):
    """Foreign predicate: ask the user once per attribute, cache the answer.

    Called from Prolog as read_py(+Attr, +Value, -YesNoAtom). The Prolog
    ask/2 clauses rely on the "yes"/"no" return to bind assertions.
    """
    if ACTIVE_SESSION is None:
        answer_atom.unify(Atom("no"))
        return True

    attribute = _to_plain_str(attribute_atom)
    candidate_value = _to_plain_str(value_atom)

    if attribute not in ACTIVE_SESSION.answers:
        ACTIVE_SESSION.answers[attribute] = ACTIVE_SESSION.prompt_for(attribute)

    matches = ACTIVE_SESSION.answers[attribute] == candidate_value
    answer_atom.unify(Atom("yes" if matches else "no"))
    return True


try:
    registerForeign(read_py, arity=3)
except Exception:
    pass


def build_prolog_engine():
    """Consult the KB and return a Prolog engine, exiting if the file is missing."""
    if not KNOWLEDGE_BASE_PATH.exists():
        print(f"Knowledge base not found: {KNOWLEDGE_BASE_PATH}")
        sys.exit(1)
    prolog_engine = Prolog()
    prolog_engine.consult(str(KNOWLEDGE_BASE_PATH))
    return prolog_engine


def main():
    """Loop over recommendation rounds until the user declines another run."""
    global ACTIVE_SESSION

    print("Restaurant Expert System - Numbered Menus")
    print("----------------------------------------")
    print("SWI home:", os.environ.get("PYSWIP_SWIPL_HOME", "<not set>"))

    prolog_engine = build_prolog_engine()
    ACTIVE_SESSION = MenuSession(prolog_engine)

    while True:
        ACTIVE_SESSION.run_once()
        again = input("\nRun another query? [Y/N]: ").strip().lower()
        if again != "y":
            break


if __name__ == "__main__":
    main()
