import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import "../components"
import "../settings"
import "../widgets"

PanelWindow {
    id: panelWindow

    anchors {
        top: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 40

    implicitWidth: 580
    implicitHeight: 400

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

        onShowVolume: {
            volumeWidget.showNormalVolume();
            pill.showOsd("volume");
        }

        onShowMute: {
            volumeWidget.showMuteOnly();
            pill.showOsd("volume");
        }

        onShowBrightness: {
            pill.showOsd("brightness");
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
        anchors.topMargin: 15

        property bool launcherOpen: false
        property string pickerMode: ""
        property bool pickerOpen: pickerMode !== ""

        property bool osdVisible: false
        property bool osdMuted: false
        property string osdType: ""
        property int osdValue: 0

        property color selectedThemeColor: "red"
        property string selectedThemeName: "Nord"
        property string selectedThemeFolder: "nord"

        property bool expanded: hover.hovered || launcherOpen || pickerOpen || osdVisible

        width: launcherOpen ? 380 : pickerOpen ? 600 : osdVisible ? 170 : hover.hovered ? 600 : 65

        height: launcherOpen ? 280 : pickerOpen ? 190 : osdVisible ? 32 : hover.hovered ? 180 : 30

        cornerRadius: expanded ? 30 : height / 2

        backgroundColor: "black"
        clip: true

        function showOsd(type) {
            osdType = type;
            osdVisible = true;

            if (type === "brightness")
                brightnessReader.running = true;

            osdTimer.restart();
        }

        Timer {
            id: osdTimer
            interval: 2000
            repeat: false

            onTriggered: {
                pill.osdVisible = false;
                pill.osdType = "";
            }
        }

        Process {
            id: brightnessReader

            command: ["brightnessctl", "-m"]
            running: false

            stdout: StdioCollector {
                id: brightnessOutput
            }

            onExited: {
                const match = brightnessOutput.text.match(/,(\d+)%/);

                if (match)
                    pill.osdValue = Number(match[1]);
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutBack
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutBack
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

        VolumeWidget {
            id: volumeWidget

            anchors.centerIn: parent
            visible: pill.osdVisible && pill.osdType === "volume"
            z: 20
        }

        BrightnessWidget {
            anchors.centerIn: parent
            value: pill.osdValue
            visible: pill.osdVisible && pill.osdType === "brightness"
            z: 20
        }

        IslandContent {
            anchors.fill: parent
            expanded: pill.expanded
            visible: pill.pickerMode === "" && !pill.osdVisible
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
