# Jogging

![](jogging.png)

Jogging is an onscreen virtual keyboard for composing and copying text. Text is edited above a resizable QWERTY keyboard.

## Setup

```Bash
sudo apt install gir1.2-gtk-4.0 python3-gi python3-docopt python3-venv python3-setuptools python3-wheel desktop-file-utils
```

Install for the current user, with an offline virtual environment, launcher, desktop entry and the supplied `keyboard.svg` icon:

```Bash
./install.sh --user
```

The default prefix is `~/.local`; the environment is at `~/.local/share/jogging/venv` and the launcher is at `~/.local/bin/jogging`. A different absolute prefix can be specified with `--prefix`.

Install system-wide, with the environment at `/opt/jogging/venv` and desktop integration at `/usr/local`:

```Bash
sudo ./install.sh --system
```

## Usage

Launch `jogging` from the application menu or run `~/.local/bin/jogging`. The source can also be run directly:

```Bash
./jogging
```

Select keys to compose text, then select `Copy` to place the entire text on the clipboard. Text can be selected or edited directly at the text area, including with a tangible keyboard. Onscreen insertion replaces selected text or inserts at the cursor. Generated identifiers and timestamps follow the same rule and add no surrounding spaces.

## Controls

|Cause                                               |Effect                                                                            |
|----------------------------------------------------|----------------------------------------------------------------------------------|
|`Shift`                                             |Lock shifted characters until selected again; both Shift controls share state     |
|`Caps`                                              |Lock uppercase letters; Shift reverses letter case                                |
|`Fn`                                                |Lock the number row to the local function actions below                           |
|`Select` followed by arrows, `Home` or `End`        |Extend the text selection until Select is disabled                                |
|`Home` / `End`                                      |Move to the beginning / end of the complete text                                  |
|`Backspace` / `Delete`                              |Delete the selection, previous character / next character                         |
|`Tab` / `Enter`                                     |Insert a tab / line break                                                         |
|`_`, `€`, `¥`, `£`                                  |Insert underscore, Euro, Chinese yuan or pound sterling directly                  |
|`UUID4T8 a–f` / `Alt+L`                             |Insert eight lowercase UUID4 hexadecimal characters, including at least one letter|
|`UUID4T8 A–F` / `Alt+U`                             |Insert eight uppercase UUID4 hexadecimal characters, including at least one letter|
|`UTC timestamp` / `Alt+T`                           |Insert current UTC time as `YYYY-MM-DDTHHMMZ`, e.g. `2026-12-01T2348Z`            |
|`Copy` / `Ctrl+Shift+C`                             |Copy all displayed text, preserving tabs and line breaks                          |
|`Clear` / `Ctrl+Shift+Delete`                       |Clear displayed text as one undoable edit                                         |
|`Ctrl+A`, `Ctrl+C`, `Ctrl+X`, `Ctrl+V` at the editor|Use native selection, copy, cut and paste                                         |
|`Ctrl+Z` / `Ctrl+Shift+Z` at the editor             |Undo / redo                                                                       |
|`Ctrl+Tab` at the editor                            |Move keyboard focus out of the text area                                          |

Onscreen locks affect onscreen keys only.

With `Fn` enabled, the twelve keys from `1` to `=` perform the following local actions.

|Cause                |Effect                                                  |
|---------------------|--------------------------------------------------------|
|`F1` / `F2` / `F3`   |Copy / Undo / Redo                                      |
|`F4` / `F5` / `F6`   |Select all / Home / End                                 |
|`F7` / `F8` / `F9`   |Insert timestamp / lowercase UUID4T8 / uppercase UUID4T8|
|`F10` / `F11` / `F12`|Insert tab / line break / Clear                         |
