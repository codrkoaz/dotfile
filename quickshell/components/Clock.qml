import QtQuick
import Quickshell

Text {
    id: clock
    // anchors.centerIn: parent
    color: "white"
    font.pixelSize: 14
    SystemClock {
        id: sysclock
        precision: SystemClock.Minutes
    }
    text: Qt.formatDateTime(sysclock.date, "h:mm AP").replace(/ AM| PM/, "")
    font {
        weight: 800
        family: "SF Pro Display"
    }
}
