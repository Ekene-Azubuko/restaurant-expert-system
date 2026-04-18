import os
import sys
import subprocess
from pathlib import Path
import tkinter as tk
from tkinter import ttk, messagebox

# --------------------------------------------------
# 1) Make SWI visible to PySwip
# --------------------------------------------------
if "PYSWIP_SWIPL_HOME" not in os.environ:
    try:
        prefix = (
            subprocess.check_output(["brew", "--prefix", "swi-prolog"]).decode().strip()
        )
        p = Path(prefix) / "lib" / "swipl"
        if p.exists():
            os.environ["PYSWIP_SWIPL_HOME"] = str(p)
    except Exception:
        pass

from pyswip import Prolog

# --------------------------------------------------
# 2) Files / constants
# --------------------------------------------------
KB_FILE = Path(__file__).with_name("restaurant_kb_gui.pl")

ATTRS_SINGLE = [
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

DOMAINS = {
    "cuisine": [
        "",
        "italian",
        "japanese",
        "indian",
        "mexican",
        "korean",
        "cafe",
        "chinese",
        "mediterranean",
        "american",
    ],
    "budget": ["", "low", "medium", "high"],
    "distance": ["", "near", "moderate", "far"],
    "dietary": ["", "none", "vegetarian", "vegan", "halal", "gluten_free"],
    "meal_type": ["", "breakfast", "lunch", "dinner", "snack"],
    "dining_mode": ["", "dine_in", "takeaway", "delivery"],
    "spice": ["", "mild", "medium", "spicy"],
    "group_size": ["", "solo", "small_group", "large_group"],
    "vibe": ["", "quiet", "casual", "trendy", "cozy", "fast"],
    "open_now": ["", "yes", "no"],
}

QUESTION_TEXT = {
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


def _to_str(x):
    return x.decode() if isinstance(x, (bytes, bytearray)) else str(x)


# --------------------------------------------------
# 3) Prolog bridge helpers
# --------------------------------------------------
def build_engine():
    if not KB_FILE.exists():
        print(f"KB not found: {KB_FILE}")
        sys.exit(1)
    pl = Prolog()
    pl.consult(str(KB_FILE))
    return pl


def clear_choices(pl):
    list(pl.query("retractall(chosen(_,_))"))


def assert_choice(pl, attr, val):
    if val:
        list(pl.query(f"assertz(chosen({attr}, {val}))"))


def query_recommendations_with_reasons(pl):
    sols = list(pl.query("recommend_with_reasons(Restaurant, Reasons)."))
    out = []
    seen = set()

    for s in sols:
        r = s["Restaurant"]
        if r in seen:
            continue
        seen.add(r)

        d = list(pl.query(f"display_name({r}, Name)."))
        name = _to_str(d[0]["Name"]) if d else _to_str(r)

        addr_q = list(pl.query(f"address({r}, Addr)."))
        addr = _to_str(addr_q[0]["Addr"]) if addr_q else "Unknown address"

        reasons = [_to_str(x) for x in s["Reasons"]]
        out.append((name, addr, reasons))

    return out


def next_question_info(pl):
    q = list(pl.query("next_question(A, Viable, Disabled).", maxresult=1))
    if not q:
        return None
    row = q[0]
    return (
        _to_str(row["A"]),
        [_to_str(x) for x in row["Viable"]],
        [_to_str(x) for x in row["Disabled"]],
    )


# --------------------------------------------------
# 4) GUI
# --------------------------------------------------
class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Restaurant Expert System")
        self.geometry("980x680")
        self.minsize(920, 620)

        style = ttk.Style(self)
        try:
            style.theme_use("clam")
        except Exception:
            pass

        style.configure("Primary.TButton", padding=10, font=("Helvetica", 12, "bold"))
        style.configure("Secondary.TButton", padding=9, font=("Helvetica", 11))

        self.pl = build_engine()

        self.current_attr = None
        self.current_var = tk.StringVar(value="")

        self._build_ui()
        self.restart()

    def _build_ui(self):
        header = ttk.Frame(self, padding=(16, 12))
        header.pack(side=tk.TOP, fill=tk.X)

        ttk.Label(
            header, text="Restaurant Expert System", font=("Helvetica", 18, "bold")
        ).pack(anchor="w")

        ttk.Label(
            header,
            text="Dynamic guided form using Prolog chosen/2, viable options, and explanations.",
            font=("Helvetica", 11),
        ).pack(anchor="w", pady=(2, 6))

        body = ttk.Frame(self)
        body.pack(fill=tk.BOTH, expand=True)

        self.left = ttk.Frame(body, padding=(16, 8))
        self.left.pack(side=tk.LEFT, fill=tk.Y)

        self.right = ttk.Frame(body, padding=(12, 12))
        self.right.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)

        ttk.Label(
            self.left, text="Current question", font=("Helvetica", 12, "bold")
        ).pack(anchor="w", pady=(4, 6))
        self.question_label = ttk.Label(self.left, text="", wraplength=320)
        self.question_label.pack(anchor="w", pady=(0, 10))

        self.option_frame = ttk.Frame(self.left)
        self.option_frame.pack(fill=tk.X, pady=(0, 10))

        self.next_btn = ttk.Button(
            self.left, text="Next >", style="Primary.TButton", command=self.on_next
        )
        self.next_btn.pack(anchor="w", pady=(8, 4))

        self.restart_btn = ttk.Button(
            self.left, text="Restart", style="Secondary.TButton", command=self.restart
        )
        self.restart_btn.pack(anchor="w")

        ttk.Label(
            self.right, text="Recommendations", font=("Helvetica", 13, "bold")
        ).pack(anchor="w")
        self.results = tk.Text(self.right, wrap="word", height=28)
        self.results.pack(fill=tk.BOTH, expand=True, pady=(6, 6))
        self.results.configure(state=tk.DISABLED)

        self.status = ttk.Label(self, text="Ready.", relief=tk.SUNKEN, anchor="w")
        self.status.pack(side=tk.BOTTOM, fill=tk.X)

    def restart(self):
        clear_choices(self.pl)
        self.results.configure(state=tk.NORMAL)
        self.results.delete("1.0", tk.END)
        self.results.configure(state=tk.DISABLED)
        self.load_next_question()

    def load_next_question(self):
        info = next_question_info(self.pl)

        for child in self.option_frame.winfo_children():
            child.destroy()

        self.current_var.set("")

        if info is None:
            self.current_attr = None
            self.question_label.config(
                text="All relevant questions have been answered."
            )
            self.show_results()
            return

        attr, viable, disabled = info
        self.current_attr = attr
        self.question_label.config(text=QUESTION_TEXT.get(attr, attr))

        for value in DOMAINS[attr]:
            if value == "":
                continue
            state = tk.NORMAL if value in viable else tk.DISABLED
            ttk.Radiobutton(
                self.option_frame, text=value, value=value, variable=self.current_var
            ).pack(anchor="w", pady=2)
            if state == tk.DISABLED:
                self.option_frame.winfo_children()[-1].configure(state=tk.DISABLED)

        self.status.config(text=f"Choose a value for {attr}.")

    def on_next(self):
        if not self.current_attr:
            return

        value = self.current_var.get().strip()
        if not value:
            messagebox.showwarning(
                "Missing selection", "Please choose one option before continuing."
            )
            return

        try:
            assert_choice(self.pl, self.current_attr, value)
            self.load_next_question()
        except Exception as e:
            messagebox.showerror("Error", str(e))
            self.status.config(text="Error.")

    def show_results(self):
        try:
            recs = query_recommendations_with_reasons(self.pl)
            self.results.configure(state=tk.NORMAL)
            self.results.delete("1.0", tk.END)

            if not recs:
                self.results.insert(
                    tk.END, "No exact match for that combination of constraints.\n"
                )
                self.results.insert(
                    tk.END,
                    "Tip: relax distance, spice, vibe, or open-now preference and try again.\n",
                )
                self.results.configure(state=tk.DISABLED)
                self.status.config(text="No exact match.")
                return

            for i, (name, addr, reasons) in enumerate(recs, 1):
                self.results.insert(tk.END, f"{i}. {name}\n")
                self.results.insert(tk.END, f"   Address: {addr}\n")
                for r in reasons:
                    self.results.insert(tk.END, f"   - {r}\n")
                self.results.insert(tk.END, "\n")

            self.results.configure(state=tk.DISABLED)
            self.status.config(text=f"{len(recs)} match(es).")

        except Exception as e:
            messagebox.showerror("Error", str(e))
            self.status.config(text="Error.")


# --------------------------------------------------
# 5) Main
# --------------------------------------------------
def main():
    print("Starting Restaurant Expert System GUI...", flush=True)
    app = App()
    app.mainloop()
    print("Goodbye!", flush=True)


if __name__ == "__main__":
    main()
