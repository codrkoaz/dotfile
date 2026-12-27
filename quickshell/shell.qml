
import Quickshell
import QtQuick
import "modules"
import "components"

ShellRoot {
    DynamicIsland {}

    PanelWindow {
        anchors {
            top: true
            left: false
            right: false
        }

        implicitHeight: 25
        color: "transparent"
    }
}
