import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import "../components"
import "../settings"

PanelWindow {
    id: panelWindow

    anchors.top: true

    margins {
        top: -7
    }

    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 35

    implicitWidth: 580
    implicitHeight: 380

    color: "transparent"

    mask: Region {
        item: pill
    }

    Ipc {
        onOpenWallpapers: {
            pill.pickerMode = "themes";
        }

        onOpenThemes: {
            pill.pickerMode = "themes";
        }
    }

    WlrLayershell.keyboardFocus: pill.pickerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Timer {
        id: grabDelay

        interval: 60
        repeat: false
        running: pill.pickerOpen
    }

    HyprlandFocusGrab {
        windows: [panelWindow]
        active: pill.pickerOpen && !grabDelay.running

        onCleared: {
            pill.pickerMode = "";
        }
    }

    IslandBackground {
        id: pill

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top

        property bool launcherOpen: false
        property string pickerMode: ""
        property bool pickerOpen: pickerMode !== ""
        property bool osdVisible: false

        property color selectedThemeColor: "#2E3440"
        property string selectedThemeName: "Nord"
        property string selectedThemeFolder: "nord"

        property bool expanded: hover.hovered || launcherOpen || pickerOpen || osdVisible

        width: launcherOpen ? 380 : pickerOpen ? 540 : osdVisible ? 320 : hover.hovered ? 530 : 68

        height: launcherOpen ? 300 : pickerOpen ? 190 : osdVisible ? 68 : hover.hovered ? 180 : 30

        cornerRadius: expanded ? 30 : height / 2

        backgroundColor: "black"

        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutBack
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Behavior on radius {
            NumberAnimation {
                duration: 100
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
            visible: pill.pickerMode === ""
        }

        Themes {
            anchors.fill: parent
            visible: pill.pickerMode === "themes"
            z: 10

            onThemeSelected: (themeName, themeColor, themeFolder) => {
                pill.selectedThemeName = themeName;
                pill.selectedThemeFolder = themeFolder;
            }

            onClosePicker: {
                pill.pickerMode = "";
            }
        }
    }
}
