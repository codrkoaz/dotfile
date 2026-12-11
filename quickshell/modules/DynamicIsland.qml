import Quickshell
import QtQuick
import "../components"
import "../theme"

PanelWindow {
    id: panelWindow

    anchors.top: true

    margins {
        top: 8
    }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 30

    implicitWidth: 560
    implicitHeight: 380

    color: "transparent"
    mask: Region {
        item: pill
    }

    IslandBackground {
        id: pill

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top

        property bool launcherOpen: false
        property string pickerMode: ""
        property bool pickerOpen: pickerMode !== ""
        property bool osdVisible: false

        property bool expanded: hover.hovered || launcherOpen || pickerOpen || osdVisible

        width: launcherOpen ? 380 : pickerOpen ? 540 : osdVisible ? 320 : hover.hovered ? 520 : 60

        height: launcherOpen ? 300 : pickerOpen ? 160 : osdVisible ? 60 : hover.hovered ? 140 : 30

        cornerRadius: expanded ? 30 : height / 2

        backgroundColor: "black"

        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 400
                easing.type: Easing.OutBack
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: 400
                easing.type: Easing.OutBack
            }
        }

        Behavior on radius {
            NumberAnimation {
                duration: 500
                easing.type: Easing.OutCubic
            }
        }

        HoverHandler {
            id: hover
        }

        Clock {
            anchors.centerIn: parent
            opacity: pill.expanded ? 0 : 1

            Behavior on opacity {
                NumberAnimation {
                    duration: 30
                }
            }
        }
        IslandContent {
            anchors.fill: parent
            expanded: pill.expanded
        }
    }
}
