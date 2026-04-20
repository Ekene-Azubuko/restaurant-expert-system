# Restaurant Expert System

A Python and SWI-Prolog restaurant recommendation system for restaurants near
the Minerva residence hall at `2250 Van Ness Ave, San Francisco, CA 94109`.

The project uses Prolog knowledge bases to store restaurant facts and matching
rules, and Python front ends to collect user preferences. The main app is a
PyQt5 desktop GUI. There are also two terminal versions: one with numbered
menus and one that accepts short natural-language answers.

## Project Structure

| File | Purpose |
| --- | --- |
| `app_gui.py` | Main PyQt5 desktop application. This is the recommended way to run the project. |
| `restaurant_kb_gui.pl` | Prolog knowledge base used by the GUI. It supports dynamic filtering, viable options, recommendations, addresses, and reasons. |
| `run_restaurant_expert_menu.py` | Terminal app that asks each question with numbered choices. |
| `run_restaurant_expert_nl.py` | Terminal app that asks questions in plain English and lets Prolog parse short text answers. |
| `restaurant_kb_ask.pl` | Prolog knowledge base used by both terminal apps. |
| `.python-version` | Pins the project to Python `3.13.7` when using `pyenv`. |
| `.venv/` | Local virtual environment, if present. |

## Requirements

You need:

- Python `3.13.x`
- SWI-Prolog
- Python package `pyswip`
- Python package `PyQt5`

On macOS, the easiest setup is:

```bash
brew install swi-prolog
```

The Python dependencies are:

```bash
python -m pip install pyswip PyQt5
```

This project has been run with:

- Python `3.13.7` in the local `.venv`
- SWI-Prolog `10.0.2`
- PySwip `0.3.3`
- PyQt5 `5.15.11`

## Quick Start

From the project directory:

```bash
cd /Users/ekene/Downloads/cs154-lba
```

If the included `.venv` directory exists, activate it:

```bash
source .venv/bin/activate
```

Then start the GUI:

```bash
python app_gui.py
```

You should see this in the terminal:

```text
Starting Restaurant Expert System GUI...
```

A desktop window titled `Restaurant Expert System` should open. Choose one
option at a time, click `Next >`, and the recommendation list will update when
the question flow is complete.

## Fresh Setup on macOS

Use these steps if `.venv` is missing, broken, or you want to recreate the
environment from scratch.

### 1. Install SWI-Prolog

```bash
brew install swi-prolog
```

Confirm it works:

```bash
swipl --version
```

### 2. Use the Project Python Version

This repo includes `.python-version` with:

```text
3.13.7
```

If you use `pyenv`, install and select that version:

```bash
pyenv install 3.13.7
pyenv local 3.13.7
```

Confirm Python:

```bash
python --version
```

Expected:

```text
Python 3.13.7
```

If you are not using `pyenv`, any compatible Python `3.13.x` installation
should work.

### 3. Create a Virtual Environment

From the project root:

```bash
python -m venv .venv
source .venv/bin/activate
```

Confirm that the shell is using the virtual environment:

```bash
which python
python --version
```

The `which python` output should point inside this project, for example:

```text
/Users/ekene/Downloads/cs154-lba/.venv/bin/python
```

### 4. Install Python Packages

```bash
python -m pip install --upgrade pip
python -m pip install pyswip PyQt5
```

Verify the imports:

```bash
python -c 'import pyswip, PyQt5; print("imports ok")'
```

Expected:

```text
imports ok
```

### 5. Run the GUI

```bash
python app_gui.py
```

## Running the Terminal Versions

The terminal versions are useful if you want to test the Prolog rules without
opening the desktop GUI.

### Numbered Menu Mode

```bash
source .venv/bin/activate
python run_restaurant_expert_menu.py
```

This version shows a numbered list for each preference. Enter the number that
matches your choice.

Example interaction:

```text
Restaurant Expert System - Numbered Menus
Answer the askables to get recommended restaurants.

What kind of food would you like today?
  1. italian
  2. indian
  3. mexican
  ...
cuisine =
```

### Natural-Language Mode

```bash
source .venv/bin/activate
python run_restaurant_expert_nl.py
```

This version accepts short phrases such as:

```text
indian
medium budget
nearby
vegetarian
lunch
dine in
spicy
small group
casual
yes
```

The Prolog knowledge base tokenizes those answers and maps them to canonical
values like `indian`, `medium`, `near`, and `vegetarian`.

## How the App Works

The GUI starts in `app_gui.py`.

1. `KnowledgeBaseAdapter` creates a PySwip `Prolog` engine.
2. The adapter consults `restaurant_kb_gui.pl`.
3. The GUI asks Prolog for the next best question using `next_question/3`.
4. The user's selected answers are asserted as Prolog `chosen/2` facts.
5. Prolog filters the restaurant set after each answer.
6. When the flow is complete, the GUI calls `recommend_with_reasons/2`.
7. Matching restaurants, addresses, and explanation lines are rendered in the
   recommendations pane.

The terminal programs use `restaurant_kb_ask.pl` instead. That file follows an
`ask/known` pattern, where Python asks the user a question and Prolog stores
the answer as a `known/3` fact for the current recommendation run.

## Checking That Everything Is Connected

Run these commands from the project root after activating `.venv`:

```bash
python --version
swipl --version
python -c 'import pyswip, PyQt5; print("imports ok")'
python -m py_compile app_gui.py run_restaurant_expert_menu.py run_restaurant_expert_nl.py
```

If all commands succeed, Python, PyQt5, PySwip, and SWI-Prolog are available.

## Troubleshooting

### `ModuleNotFoundError: No module named 'pyswip'`

The active Python environment does not have PySwip installed.

Activate the virtual environment and install it:

```bash
source .venv/bin/activate
python -m pip install pyswip
```

If you have multiple Python installations, confirm that `python` points into
the project:

```bash
which python
```

### `ModuleNotFoundError: No module named 'PyQt5'`

The active Python environment does not have PyQt5 installed.

```bash
source .venv/bin/activate
python -m pip install PyQt5
```

### PySwip Cannot Find SWI-Prolog

First confirm SWI-Prolog is installed:

```bash
swipl --version
```

If that command fails on macOS, install SWI-Prolog:

```bash
brew install swi-prolog
```

The Python files try to set `PYSWIP_SWIPL_HOME` automatically when SWI-Prolog
was installed by Homebrew. If PySwip still cannot find it, set the variable
manually:

```bash
export PYSWIP_SWIPL_HOME="$(brew --prefix swi-prolog)/lib/swipl"
python app_gui.py
```

### The GUI Does Not Open

Make sure you are running the app from a normal desktop terminal, not from a
headless SSH session:

```bash
python app_gui.py
```

If the command exits immediately, read the traceback in the terminal. The most
common causes are missing `PyQt5`, missing `pyswip`, or SWI-Prolog not being
installed.

### The Wrong Python Is Running

If `python3` points to Anaconda or another global Python, activate the local
environment and use `python`:

```bash
source .venv/bin/activate
which python
python app_gui.py
```

You can also run the project without activating by calling the virtual
environment directly:

```bash
.venv/bin/python app_gui.py
```

## Development Notes

- Add or edit restaurant facts in `restaurant_kb_gui.pl` for the GUI.
- Add or edit terminal-mode facts in `restaurant_kb_ask.pl`.
- Keep the domains in the Python files and Prolog knowledge bases aligned.
- The GUI uses `chosen/2` facts to track answers during one session.
- The terminal apps use `known/3` facts and reset them between runs.

After changing Python files, run:

```bash
python -m py_compile app_gui.py run_restaurant_expert_menu.py run_restaurant_expert_nl.py
```

After changing Prolog rules, restart the Python app so the Prolog knowledge
base is consulted again.
