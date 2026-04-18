# Restaurant Expert System

Tkinter GUI for a mock restaurant recommendation expert system backed by
SWI-Prolog and PySwip.

## Files

- `app_gui.py` - main Tkinter GUI application.
- `restaurant_kb_gui.pl` - Prolog knowledge base used by the GUI.
- `run_restaurant_expert_menu.py` - menu-driven terminal version.
- `run_restaurant_expert_yes_no.py` - yes/no terminal version.
- `run_restaurant_expert_nl.py` - natural-language terminal version.
- `prolog.py` - alternate Python/Tk prototype.

## macOS Setup

These steps reproduce the working local deployment on macOS using Homebrew and
pyenv.

### 1. Install system dependencies

Install Homebrew if needed, then install SWI-Prolog and Tcl/Tk:

```bash
brew install swi-prolog tcl-tk
```

`swi-prolog` is required by PySwip. `tcl-tk` is required so pyenv can build a
Python interpreter with working Tkinter support.

### 2. Install Python with pyenv

Install pyenv if needed:

```bash
brew install pyenv
```

Then build Python `3.13.7` with Homebrew Tcl/Tk enabled:

```bash
env \
  CPPFLAGS="$(pkg-config --cflags tcl tk)" \
  LDFLAGS="$(pkg-config --libs-only-L tcl tk)" \
  PKG_CONFIG_PATH="/opt/homebrew/opt/tcl-tk/lib/pkgconfig" \
  TCLTK_CFLAGS="$(pkg-config --cflags tcl tk)" \
  TCLTK_LIBS="$(pkg-config --libs tcl tk)" \
  pyenv install -f 3.13.7
```

The install log should include:

```text
python-build: use tcl-tk from homebrew
```

Set the project to use that Python:

```bash
pyenv local 3.13.7
```

This creates `.python-version` with:

```text
3.13.7
```

### 3. Install Python dependency

From the project directory:

```bash
python3 -m pip install pyswip
```

### 4. Verify the environment

Check that the local Python is the pyenv build:

```bash
python3 --version
pyenv version
```

Expected:

```text
Python 3.13.7
3.13.7 (set by .../.python-version)
```

Check that Tkinter and PySwip import:

```bash
python3 -c 'import tkinter, pyswip; print("ok")'
```

Check that Tk can actually create a window:

```bash
python3 -c 'import tkinter as tk; root=tk.Tk(); root.withdraw(); print("tk ok"); root.destroy()'
```

Expected:

```text
tk ok
```

## Run the GUI

From the project directory:

```bash
python3 app_gui.py
```

You should see:

```text
Starting Restaurant Expert System GUI...
```

and the Tkinter window should open.

## Run the Terminal Versions

Numbered menu mode:

```bash
python3 run_restaurant_expert_menu.py
```

Yes/no prompt mode:

```bash
python3 run_restaurant_expert_yes_no.py
```

This version asks questions such as:

```text
cuisine = italian? [y/n]:
```

After you answer `y` for an attribute, the system does not ask other values for
that same attribute.

Natural-language mode:

```bash
python3 run_restaurant_expert_nl.py
```

## Troubleshooting

### `ModuleNotFoundError: No module named '_tkinter'`

The pyenv Python was built without Tcl/Tk support. Install Homebrew `tcl-tk`
and rebuild Python using the command in step 2.

### `macOS 26 (2602) or later required, have instead 16 (1602) !`

The app is using a Python/Tk build that links against an incompatible Tk
runtime. Remove any old virtualenv and use the pyenv Python from this README:

```bash
rm -rf .venv
pyenv local 3.13.7
python3 app_gui.py
```

### `ModuleNotFoundError: No module named 'pyswip'`

Install PySwip into the active pyenv Python:

```bash
python3 -m pip install pyswip
```

### PySwip cannot find SWI-Prolog

Install SWI-Prolog with Homebrew:

```bash
brew install swi-prolog
```

`app_gui.py` attempts to set `PYSWIP_SWIPL_HOME` automatically from:

```bash
brew --prefix swi-prolog
```

If needed, set it manually before launching the app:

```bash
export PYSWIP_SWIPL_HOME="$(brew --prefix swi-prolog)/lib/swipl"
python3 app_gui.py
```
