import Quickshell
import QtQuick
import "../components"

PanelWindow {
    anchors.top: true
    margins {
        top: -18
    }

    implicitHeight: 60
    implicitWidth: 320
    color: "transparent"

    Rectangle {
        id: pill
        property bool hovered: false

        anchors.centerIn: parent
        width: hovered ? 200 : 120
        height: hovered ? 50 : 40

        radius: height / 2
        color: "#111111"
        Clock {}

        Behavior on width {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutBack
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: pill.hovered = containsMouse
        }
    }
}
