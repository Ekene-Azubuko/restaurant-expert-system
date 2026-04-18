# natural-language prompts + Prolog token parsing

import os
import subprocess
from pathlib import Path

# Ensure SWI is discoverable
if "PYSWIP_SWIPL_HOME" not in os.environ:
    try:
        prefix = (
            subprocess.check_output(["brew", "--prefix", "swi-prolog"]).decode().strip()
        )
        cand = Path(prefix) / "lib" / "swipl"
        if cand.exists():
            os.environ["PYSWIP_SWIPL_HOME"] = str(cand)
    except Exception:
        pass

from pyswip import Prolog, registerForeign, Atom

KB_FILE = Path(__file__).with_name("restaurant_kb_ask.pl")

NL_PROMPTS = {
    "cuisine": "What kind of food are you in the mood for? ",
    "budget": "How much are you willing to spend? ",
    "distance": "How far are you willing to travel? ",
    "dietary": "Any dietary restrictions? ",
    "meal_type": "What kind of meal do you want right now? ",
    "dining_mode": "Would you like to dine in, take away, or get delivery? ",
    "spice": "How spicy do you want the food to be? ",
    "group_size": "Are you eating alone, with a small group, or a large group? ",
    "vibe": "What kind of atmosphere are you looking for? ",
    "open_now": "Should the place be open right now? ",
}


def _to_str(x):
    return x.decode() if isinstance(x, (bytes, bytearray)) else str(x)


def read_line_py(a, s):
    attr = _to_str(a)
    prompt = NL_PROMPTS.get(attr, f"{attr}: ")
    line = input(prompt).strip()
    s.unify(Atom(line))
    return True


registerForeign(read_line_py, arity=2)


def main():
    pl = Prolog()
    pl.consult(str(KB_FILE))

    print("Restaurant Expert System - Natural Language Mode")
    print("Answer with short phrases. Prolog will interpret them.\n")

    list(pl.query("collect_nl_preferences"))

    sols = list(pl.query("recommend(Restaurant)."))
    if sols:
        seen = set()
        print("\nRecommended restaurants (exact matches):")
        for s in sols:
            r = s["Restaurant"]
            if r in seen:
                continue
            seen.add(r)
            name_q = list(pl.query(f"display_name({r}, Name)."))
            name = name_q[0]["Name"]
            print(" -", _to_str(name))
    else:
        print("\nNo exact match. Try relaxing distance, open-now, vibe, or spice.")


if __name__ == "__main__":
    main()
