#!/usr/bin/env python3
"""Smoother typing and unlock animation. Run from the dotfile folder."""
import re
import shutil
import sys
from pathlib import Path

FILE = Path("quickshell/lockscreen/LockView.qml")

if not FILE.is_file():
    sys.exit("Nothing changed: run this from your dotfile folder.")

text = FILE.read_text()
if "shown" in text:
    sys.exit("Nothing changed: the smooth version is already there.")


def edit(pattern, new, expected=1, flags=0):
    global text
    text, count = re.subn(pattern, new, text, flags=flags)
    if count != expected:
        sys.exit(f"Nothing changed: could not find {pattern!r}")


# Big clock shrinks and glides up into the pill
edit(r"( *)font\.pixelSize: view\.height \* 0\.25\n", r"""\g<0>
\1anchors.verticalCenterOffset: view.unlocking ? 32.75 - view.height / 2 : 0
\1scale: view.unlocking ? 14 / font.pixelSize : 1

\1Behavior on anchors.verticalCenterOffset {
\1    NumberAnimation { duration: 500; easing.type: Easing.InOutCubic }
\1}
\1Behavior on scale {
\1    NumberAnimation { duration: 500; easing.type: Easing.InOutCubic }
\1}
""")

# Fade only once it has nearly arrived
edit(r"Behavior on opacity \{ NumberAnimation \{ duration: 300 \} \}",
     "Behavior on opacity { SequentialAnimation { PauseAnimation { duration: 320 } NumberAnimation { duration: 180 } } }", 2)
edit(r"Behavior on opacity \{ NumberAnimation \{ duration: 250 \} \}",
     "Behavior on opacity { SequentialAnimation { PauseAnimation { duration: 350 } NumberAnimation { duration: 200 } } }")
edit(r"interval: 450\n", "interval: 650\n")

# Pill grows without bouncing
edit(r"duration: 180\n(\s*)easing\.type: Easing\.OutBack", r"duration: 220\n\1easing.type: Easing.OutCubic")

# Each dot pops in, and existing dots stay put
edit(r"            Repeater \{\n                model: input\.text\.length\n.*?\n            \}\n",
     """            Repeater {
                model: 32

                Rectangle {
                    required property int index
                    readonly property bool shown: index < input.text.length

                    width: 7
                    height: 7
                    radius: 4
                    color: "#f2ead8"

                    visible: shown
                    scale: shown ? 1 : 0

                    Behavior on scale {
                        NumberAnimation { duration: 160; easing.type: Easing.OutBack }
                    }
                }
            }
""", flags=re.S)

backup = Path.home() / "dotfile-backup"
backup.mkdir(exist_ok=True)
shutil.copy2(FILE, backup / "LockView-before-smooth.qml")
FILE.write_text(text)
print("Done. Old file saved in", backup)
