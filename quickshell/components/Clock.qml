
import QtQuick
import Quickshell
import "../settings"

Text {
    id: clock

    color: Colors.foreground
    font.pixelSize: 14

    SystemClock {
        id: sysclock
        precision: SystemClock.Minutes
    }

    text: Qt.formatDateTime(sysclock.date, "h:mm AP").replace(/ AM| PM/, "")

    font {
        weight: 600
        family: "SF Pro Display"
    }
}
