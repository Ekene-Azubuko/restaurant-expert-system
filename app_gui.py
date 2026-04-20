"""PyQt5 front-end for the Restaurant Expert System.

This file wires a dynamic, guided question flow to the Prolog knowledge base
in restaurant_kb_gui.pl. Prolog drives which question to ask next through
next_question/3 and reports viable values, so the GUI never hard-codes
funnel order or branch logic. Three cooperating classes keep responsibilities
apart: KnowledgeBaseAdapter isolates every PySwip call, SessionController
holds per-session state and picks the next question, and RestaurantExpertApp
is the Qt widget that renders controls and relays user actions to the
controller. Qt replaces Tkinter here because macOS ships an old system Tk
that does not adapt ttk colours to Dark Mode, leaving our labels invisible;
Qt renders through its own stack and sidesteps that problem entirely.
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

from pyswip import Prolog  # noqa: E402

from PyQt5.QtWidgets import (  # noqa: E402
    QApplication,
    QButtonGroup,
    QHBoxLayout,
    QLabel,
    QMainWindow,
    QMessageBox,
    QPushButton,
    QRadioButton,
    QStatusBar,
    QTextEdit,
    QVBoxLayout,
    QWidget,
)


KNOWLEDGE_BASE_PATH = Path(__file__).with_name("restaurant_kb_gui.pl")

# Stable order of askables. The Prolog funnel owns runtime ordering through
# next_question/3, but the GUI needs a deterministic list for its widgets.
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

ATTRIBUTE_DOMAINS = {
    "cuisine": [
        "italian",
        "indian",
        "mexican",
        "korean",
        "chinese",
        "mediterranean",
    ],
    "budget": ["low", "medium", "high"],
    "distance": ["near", "moderate", "far"],
    "dietary": ["none", "vegetarian", "vegan", "halal", "gluten_free"],
    "meal_type": ["breakfast", "lunch", "dinner", "snack"],
    "dining_mode": ["dine_in", "takeaway", "delivery"],
    "spice": ["mild", "medium", "spicy"],
    "group_size": ["solo", "small_group", "large_group"],
    "vibe": ["quiet", "casual", "trendy", "cozy", "fast"],
    "open_now": ["yes", "no"],
}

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
    """Decode pyswip bytes or stringify atoms so UI code sees plain str."""
    if isinstance(value, (bytes, bytearray)):
        return value.decode()
    return str(value)


class KnowledgeBaseAdapter:
    """Thin wrapper over the PySwip engine for the restaurant KB.

    Keeps every Prolog query syntactically local to this class so the rest
    of the program never needs to think about atom quoting or result shapes.
    """

    def __init__(self, kb_path):
        """Consult the Prolog KB; exit early if the file is missing."""
        if not kb_path.exists():
            print(f"KB not found: {kb_path}")
            sys.exit(1)
        self._prolog = Prolog()
        self._prolog.consult(str(kb_path))

    def clear_selections(self):
        """Retract every chosen/2 fact so the session starts from scratch."""
        list(self._prolog.query("retractall(chosen(_,_))"))

    def assert_selection(self, attribute, value):
        """Record the user's answer as a chosen/2 fact in the KB."""
        if not value:
            return
        list(self._prolog.query(f"assertz(chosen({attribute}, {value}))"))

    def next_question(self):
        """Ask Prolog which askable to pose next and its viable values.

        Returns (attribute, viable_values, disabled_values) or None when the
        funnel has exhausted the relevant askables.
        """
        results = list(
            self._prolog.query("next_question(A, Viable, Disabled).", maxresult=1)
        )
        if not results:
            return None
        row = results[0]
        return (
            _to_plain_str(row["A"]),
            [_to_plain_str(value) for value in row["Viable"]],
            [_to_plain_str(value) for value in row["Disabled"]],
        )

    def recommendations_with_reasons(self):
        """Collect unique (name, address, reasons) tuples for current state."""
        solutions = list(
            self._prolog.query("recommend_with_reasons(Restaurant, Reasons).")
        )
        seen_restaurants = set()
        results = []

        for solution in solutions:
            restaurant_atom = solution["Restaurant"]
            if restaurant_atom in seen_restaurants:
                continue
            seen_restaurants.add(restaurant_atom)

            display_rows = list(
                self._prolog.query(f"display_name({restaurant_atom}, Name).")
            )
            display_name = (
                _to_plain_str(display_rows[0]["Name"])
                if display_rows
                else _to_plain_str(restaurant_atom)
            )

            address_rows = list(
                self._prolog.query(f"address({restaurant_atom}, Addr).")
            )
            address = (
                _to_plain_str(address_rows[0]["Addr"])
                if address_rows
                else "Unknown address"
            )

            reasons = [_to_plain_str(item) for item in solution["Reasons"]]
            results.append((display_name, address, reasons))

        return results


class SessionController:
    """Tracks the current question and delegates state changes to the KB."""

    def __init__(self, knowledge_base):
        """Bind the controller to a KnowledgeBaseAdapter instance."""
        self._kb = knowledge_base
        self._current_attribute = None

    @property
    def current_attribute(self):
        """Name of the askable currently being posed, or None if finished."""
        return self._current_attribute

    def start_session(self):
        """Reset the KB and advance to the first question."""
        self._kb.clear_selections()
        return self.advance()

    def advance(self):
        """Fetch the next question from Prolog and cache its attribute."""
        next_info = self._kb.next_question()
        if next_info is None:
            self._current_attribute = None
            return None
        self._current_attribute, _, _ = next_info
        return next_info

    def record_answer(self, value):
        """Store the user's pick and move the funnel forward one step."""
        if not self._current_attribute:
            return None
        self._kb.assert_selection(self._current_attribute, value)
        return self.advance()

    def current_recommendations(self):
        """Return recommendations that match every selection so far."""
        return self._kb.recommendations_with_reasons()


class RestaurantExpertApp(QMainWindow):
    """Qt window that drives the guided question flow and shows results."""

    def __init__(self, controller):
        """Build the window, bind the controller, and start a session."""
        super().__init__()
        self._controller = controller
        self._option_buttons = []
        self._option_group = None

        self.setWindowTitle("Restaurant Expert System")
        self.resize(980, 680)
        self.setMinimumSize(920, 620)

        self._build_layout()
        self.restart_session()

    def _build_layout(self):
        """Create the two-pane layout and persistent widgets."""
        central = QWidget(self)
        self.setCentralWidget(central)

        outer = QVBoxLayout(central)
        outer.setContentsMargins(16, 12, 16, 12)
        outer.setSpacing(10)

        title_label = QLabel("Restaurant Expert System")
        title_font = title_label.font()
        title_font.setPointSize(18)
        title_font.setBold(True)
        title_label.setFont(title_font)
        outer.addWidget(title_label)

        subtitle_label = QLabel(
            "Dynamic guided form using Prolog chosen/2, viable options, "
            "and explanations."
        )
        outer.addWidget(subtitle_label)

        body = QHBoxLayout()
        body.setSpacing(16)
        outer.addLayout(body, 1)

        left_container = QWidget()
        left_layout = QVBoxLayout(left_container)
        left_layout.setContentsMargins(0, 8, 0, 0)
        left_layout.setSpacing(8)
        left_container.setMinimumWidth(340)
        left_container.setMaximumWidth(380)
        body.addWidget(left_container)

        question_header = QLabel("Current question")
        header_font = question_header.font()
        header_font.setPointSize(12)
        header_font.setBold(True)
        question_header.setFont(header_font)
        left_layout.addWidget(question_header)

        self._question_label = QLabel("")
        self._question_label.setWordWrap(True)
        left_layout.addWidget(self._question_label)

        self._options_container = QWidget()
        self._options_layout = QVBoxLayout(self._options_container)
        self._options_layout.setContentsMargins(0, 0, 0, 0)
        self._options_layout.setSpacing(4)
        left_layout.addWidget(self._options_container)

        left_layout.addStretch(1)

        self._next_button = QPushButton("Next >")
        self._next_button.clicked.connect(self._on_next_clicked)
        left_layout.addWidget(self._next_button)

        self._restart_button = QPushButton("Restart")
        self._restart_button.clicked.connect(self.restart_session)
        left_layout.addWidget(self._restart_button)

        right_container = QWidget()
        right_layout = QVBoxLayout(right_container)
        right_layout.setContentsMargins(0, 8, 0, 0)
        right_layout.setSpacing(6)
        body.addWidget(right_container, 1)

        results_header = QLabel("Recommendations")
        results_header_font = results_header.font()
        results_header_font.setPointSize(13)
        results_header_font.setBold(True)
        results_header.setFont(results_header_font)
        right_layout.addWidget(results_header)

        self._results_text = QTextEdit()
        self._results_text.setReadOnly(True)
        right_layout.addWidget(self._results_text, 1)

        self._status_bar = QStatusBar()
        self._status_bar.showMessage("Ready.")
        self.setStatusBar(self._status_bar)

    def restart_session(self):
        """Clear results and restart the question flow from the first askable."""
        self._results_text.clear()
        next_info = self._controller.start_session()
        self._render_question(next_info)

    def _render_question(self, next_info):
        """Update the left pane with the current question, or finish the flow."""
        self._clear_option_buttons()

        if next_info is None:
            self._question_label.setText("All relevant questions have been answered.")
            self._show_recommendations()
            return

        attribute, viable_values, _disabled_values = next_info
        self._question_label.setText(QUESTION_PROMPTS.get(attribute, attribute))

        self._option_group = QButtonGroup(self._options_container)
        self._option_group.setExclusive(True)

        for value in ATTRIBUTE_DOMAINS[attribute]:
            radio = QRadioButton(value)
            if value not in viable_values:
                radio.setEnabled(False)
            self._option_group.addButton(radio)
            self._options_layout.addWidget(radio)
            self._option_buttons.append(radio)

        self._status_bar.showMessage(f"Choose a value for {attribute}.")

    def _clear_option_buttons(self):
        """Remove previous-round radio buttons before rendering the next."""
        for button in self._option_buttons:
            self._options_layout.removeWidget(button)
            button.deleteLater()
        self._option_buttons = []
        self._option_group = None

    def _selected_option_value(self):
        """Return the currently checked radio button's text, or None."""
        for button in self._option_buttons:
            if button.isChecked():
                return button.text()
        return None

    def _on_next_clicked(self):
        """Record the selection, handle empty input, and advance the flow."""
        if not self._controller.current_attribute:
            return

        value = self._selected_option_value()
        if not value:
            QMessageBox.warning(
                self,
                "Missing selection",
                "Please choose one option before continuing.",
            )
            return

        try:
            next_info = self._controller.record_answer(value)
            self._render_question(next_info)
        except Exception as error:
            QMessageBox.critical(self, "Error", str(error))
            self._status_bar.showMessage("Error.")

    def _show_recommendations(self):
        """Render the current match list, with a fallback message if empty."""
        try:
            recommendations = self._controller.current_recommendations()
            self._results_text.clear()

            if not recommendations:
                self._results_text.append(
                    "No exact match for that combination of constraints."
                )
                self._results_text.append(
                    "Tip: relax distance, spice, vibe, or open-now "
                    "preference and try again."
                )
                self._status_bar.showMessage("No exact match.")
                return

            for index, (name, address, reasons) in enumerate(recommendations, 1):
                self._results_text.append(f"{index}. {name}")
                self._results_text.append(f"   Address: {address}")
                for reason in reasons:
                    self._results_text.append(f"   - {reason}")
                self._results_text.append("")

            self._status_bar.showMessage(f"{len(recommendations)} match(es).")

        except Exception as error:
            QMessageBox.critical(self, "Error", str(error))
            self._status_bar.showMessage("Error.")


def main():
    """Compose the KB adapter, controller, and view, then run the Qt loop."""
    print("Starting Restaurant Expert System GUI...", flush=True)
    knowledge_base = KnowledgeBaseAdapter(KNOWLEDGE_BASE_PATH)
    controller = SessionController(knowledge_base)

    qt_app = QApplication(sys.argv)
    window = RestaurantExpertApp(controller)
    window.show()
    exit_code = qt_app.exec_()
    print("Goodbye!", flush=True)
    sys.exit(exit_code)


if __name__ == "__main__":
    main()
