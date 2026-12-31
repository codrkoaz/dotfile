#!/usr/bin/env python3
"""Add the unlock transition to the lock screen. Run from the dotfile folder."""
import re
import shutil
import sys
from pathlib import Path

FILE = Path("quickshell/lockscreen/LockView.qml")

if not FILE.is_file():
    sys.exit("Nothing changed: run this from your dotfile folder.")

text = FILE.read_text()
if "unlocking" in text:
    sys.exit("Nothing changed: the transition is already there.")


def edit(pattern, new):
    global text
    text, count = re.subn(pattern, new, text)
    if count != 1:
        sys.exit(f"Nothing changed: could not find {pattern!r}")


edit(r"    property bool checking: false\n", r"""\g<0>    property bool unlocking: false

    // Let the animation finish before closing
    Timer {
        id: unlockTimer
        interval: 450
        onTriggered: view.unlocked()
    }

""")

edit(r"view\.unlocked\(\);\n            \} else", "view.unlocking = true;\n                unlockTimer.start();\n            } else")
edit(r'if \(checking \|\| input\.text === ""\)', 'if (checking || unlocking || input.text === "")')
edit(r"readOnly: view\.checking\n", "readOnly: view.checking || view.unlocking\n")

# Fade out the big clock
edit(r"( *)autoPaddingEnabled: false\n", r"""\g<0>\1opacity: view.unlocking ? 0 : 1
\1Behavior on opacity { NumberAnimation { duration: 300 } }
""")
edit(r"( *)opacity: ([0-9.]+)(.*\n\s*layer\.enabled: true\n\s*layer\.effect)",
     r"\1opacity: view.unlocking ? 0 : \2\n\1Behavior on opacity { NumberAnimation { duration: 300 } }\3")

# Shrink the pill back to the island pill
edit(r"width: input\.text\.length === 0 \? 50 :", "width: view.unlocking ? 60 : input.text.length === 0 ? 50 :")
edit(r"        height: 30\n        radius: 15\n", """        height: view.unlocking ? 25.5 : 30
        radius: height / 2
        Behavior on height { NumberAnimation { duration: 180 } }
""")
edit(r"visible: input\.text\.length === 0\n", "visible: input.text.length === 0 && !view.unlocking\n")

edit(r"        Row \{\n            id: dots\n", """        Text {
            anchors.centerIn: parent
            opacity: view.unlocking ? 1 : 0

            text: Qt.formatDateTime(clock.date, "h:mm AP").replace(/ AM| PM/, "")
            color: "white"
            font.pixelSize: 14
            font.weight: 600
            font.family: "SF Pro Display"

            Behavior on opacity { NumberAnimation { duration: 250 } }
        }

""" + r"\g<0>")

backup = Path.home() / "dotfile-backup"
backup.mkdir(exist_ok=True)
shutil.copy2(FILE, backup / "LockView.qml")
FILE.write_text(text)
print("Done. Old file saved in", backup)
