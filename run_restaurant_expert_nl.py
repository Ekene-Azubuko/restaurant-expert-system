"""Natural-language front-end for the Restaurant Expert System.

The user types free-text answers and Prolog token rules in restaurant_kb_ask.pl
map each reply to a canonical askable value. PySwip bridges the two sides
through the read_line_py/2 foreign predicate registered at import time.
"""

import os
import subprocess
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

from pyswip import Prolog, registerForeign, Atom  # noqa: E402


KNOWLEDGE_BASE_PATH = Path(__file__).with_name("restaurant_kb_ask.pl")

# Conversational prompts shown to the user for each askable. The Prolog tokens
# only fire on the reply, so these strings are free to sound natural.
NATURAL_LANGUAGE_PROMPTS = {
    "cuisine": "What kind of food are you in the mood for? ",
    "budget": "How much are you willing to spend? ",
    "distance": "How far are you willing to travel? ",
    "dietary": "Any dietary restrictions? ",
    "meal_type": "What kind of meal do you want right now? ",
    "dining_mode": "Would you like to dine in, take away, or get delivery? ",
    "spice": "How spicy do you want the food to be? ",
    "group_size": ("Are you eating alone, with a small group, or a large group? "),
    "vibe": "What kind of atmosphere are you looking for? ",
    "open_now": "Should the place be open right now? ",
}


def _to_plain_str(value):
    """Decode bytes or stringify atoms so UI code sees plain str."""
    if isinstance(value, (bytes, bytearray)):
        return value.decode()
    return str(value)


def read_line_py(attribute_atom, line_atom):
    """Foreign predicate: prompt the user for one askable and bind their reply.

    Called from Prolog as read_line_py(+Attr, -LineAtom). The Prolog token
    rules in restaurant_kb_ask.pl tokenise the returned atom and select a
    canonical value.
    """
    attribute = _to_plain_str(attribute_atom)
    prompt = NATURAL_LANGUAGE_PROMPTS.get(attribute, f"{attribute}: ")
    user_reply = input(prompt).strip()
    line_atom.unify(Atom(user_reply))
    return True


registerForeign(read_line_py, arity=2)


class NaturalLanguageSession:
    """Drives one round of NL preference collection and shows matches."""

    def __init__(self, prolog_engine):
        """Bind the session to a live Prolog engine."""
        self._prolog = prolog_engine

    def collect_preferences(self):
        """Ask Prolog to drive collect_nl_preferences/0, which re-enters read_line_py."""
        list(self._prolog.query("collect_nl_preferences"))

    def pretty_name(self, restaurant_atom):
        """Resolve a restaurant atom to its display name."""
        results = list(self._prolog.query(f"display_name({restaurant_atom}, Name)."))
        if results:
            return _to_plain_str(results[0]["Name"])
        return str(restaurant_atom)

    def run_once(self):
        """Collect preferences, then print exact restaurant matches."""
        print("Restaurant Expert System - Natural Language Mode")
        print("Answer with short phrases. Prolog will interpret them.\n")

        self.collect_preferences()

        solutions = list(self._prolog.query("recommend(Restaurant)."))
        if not solutions:
            print(
                "\nNo exact match. Try relaxing distance, " "open-now, vibe, or spice."
            )
            return

        seen_restaurants = set()
        print("\nRecommended restaurants (exact matches):")
        for solution in solutions:
            restaurant_atom = solution["Restaurant"]
            if restaurant_atom in seen_restaurants:
                continue
            seen_restaurants.add(restaurant_atom)
            print(" -", self.pretty_name(restaurant_atom))


def build_prolog_engine():
    """Create a Prolog engine with the ask/known KB consulted."""
    prolog_engine = Prolog()
    prolog_engine.consult(str(KNOWLEDGE_BASE_PATH))
    return prolog_engine


def main():
    """Run a single NL recommendation round."""
    prolog_engine = build_prolog_engine()
    session = NaturalLanguageSession(prolog_engine)
    session.run_once()


if __name__ == "__main__":
    main()
