# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

The notes below add to AGENTS.md. Where the two disagree, this file is right.

## Corrections to AGENTS.md

- A new file does **not** need `git add` before `./setup sync`. `files_in` in `setup` uses `git ls-files -co --exclude-standard`, so untracked files are installed too and only ignored ones are skipped. Don't leave stray files under `home/`.

## Verification

- There are no tests, and `./setup check` **does not look at QML at all**. A QML change is only verified by loading it: run a `_probe*.qml` with `qs -p`, or sync and read the running shell's log (`qs log`).
- `./setup sync` changes the user's live desktop. `./setup sync --dry-run` says what would be copied.
- To check a single Python file: `python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read())' FILE`; a single Lua file: `luac -p FILE`.
- Many `scripts/*.py` run standalone and print JSON, e.g. `scripts/theme_manager.py extract-colors PATH`. Its `set-wallpaper` and `push-*` actions write to the real system.
- The login screen is developed with `sddm-greeter-qt6 --test-mode` against the working tree.

## How the shell fits together

- **Screens**: `shell.qml` builds every surface (bar, desktop, dock, notes deck) once per screen through `Variants`. Every screen has a full bar and island, but only one is *live*, following focus. `root.island` in `shell.qml` is the live one.
- **Wiring**: services that must not depend on each other are joined in `shell.qml` with `Connections`, not by importing one another.
- **The island** (`bar/widgets/DynamicIsland.qml`) has one file per panel in `bar/island/`. `IslandState.qml` ranks what it shows: panel > notification > transient (OSD) > summary > modules. Sizes are declared up front (module details in `ModuleService.catalogue`) because the island animates to a size before its content exists.
- **Settings**: `SettingsService` holds every preference, stored in `~/.local/state/quickshell/settings.json`. Write only through `SettingsService.set(key, value)`.
- **Palette**: `ThemeService` runs `theme_manager.py`, whose `push_palette` walks `PALETTE_WRITERS` to repaint the other programs. Each can be switched off with the `themeTargets` setting.
- **Keys**: `ShortcutService` writes the active profile's keys to `keys.tsv` and reloads Hyprland. `keybinds.lua` binds a key to a `GlobalShortcut` name, and the action lives in `shell.qml`.
- **Command line**: `home/.local/bin/impasto` calls the `IpcHandler` targets in `Commands.qml` (`qs ipc call <target> <verb> <args>`). Every answer is one line of JSON, `{"ok": true, ...}` or `{"error": "..."}`.
- **Hyprland overrides**: after each module, `hyprland.lua` loads `~/.config/hypr/custom/<module>.lua` if it exists. That folder is the user's own; never install into it.

## Changes that touch several files

- **A setting**: an initialiser in `Store` and a `readonly property alias` in `SettingsService.qml`. If it belongs to the machine or person rather than a profile, also add it to `machineKeys`, or it will be switched and exported with profiles.
- **A bar module**: a file in `bar/modules/`, a row in `ModuleService.catalogue`, and a line in `bar/modules/Module.qml`. Desktop faces are listed per theme in `DesktopService.faces`.
- **A bar or control centre button**: a door in `ControlsService`, or a row in `ModuleService`.
- **A shell shortcut**: a `GlobalShortcut` in `shell.qml`, a bind in `keybinds.lua`, and a row in `ShortcutService.catalogue` whose description matches the bind's exactly.
- **A themed program**: a writer in `theme_manager.py`, a row in `PALETTE_WRITERS`, and its id in the target list in `settings/AppearanceSection.qml`.
- **An `impasto` command**: a function in `Commands.qml` and a row in `COMMANDS` in `home/.local/bin/impasto`. Completion reads that table by itself.
- **Text on screen**: wrap it in `Tr.t("English text")` and add the Spanish to `theme/Tr.qml`, which is keyed by the English string. A missing entry silently stays in English.

## Conventions

- Source files open with the boxed header (spaced-out title, one-line description, repository address). Copy it from a neighbouring file; the README asks for it to be kept.
- Commits follow `type(scope): summary`, with scopes such as `quickshell`, `hypr` and `repo`.
- Restarting a running `Process` does nothing. Queue the latest request and start it when the current run exits, as `ThemeService` does.
