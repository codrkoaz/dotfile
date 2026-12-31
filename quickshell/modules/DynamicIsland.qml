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

    property bool launcherOpen: false
    property bool launcherVisible: false
    anchors {
        top: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 63

    implicitWidth: 580
    implicitHeight: 480

    color: "transparent"

    mask: Region {
        item: pill
    }

    function closeLauncher() {
        if (!launcherVisible)
            return;

        launcherOpen = false;
        launcherCloseTimer.restart();
    }

    Timer {
        id: launcherCloseTimer

        interval: 250
        repeat: false

        onTriggered: {
            panelWindow.launcherVisible = false;
        }
    }

    Ipc {
        onOpenWallpapers: {
            pill.pickerMode = "themes";
        }

        onOpenThemes: {
            pill.pickerMode = "themes";
        }

        onOpenLauncher: {
            if (panelWindow.launcherOpen) {
                panelWindow.closeLauncher();
            } else {
                launcherCloseTimer.stop();
                panelWindow.launcherVisible = true;
                panelWindow.launcherOpen = true;
                pill.pickerMode = "";
                pill.osdVisible = false;
            }
        }

        onOpenPowerMenu: {
            launcherCloseTimer.stop();
            panelWindow.launcherOpen = false;
            panelWindow.launcherVisible = false;
            pill.osdVisible = false;
            pill.pickerMode = "power";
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

    WlrLayershell.keyboardFocus: (pill.pickerOpen || panelWindow.launcherOpen) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Timer {
        id: grabDelay

        interval: 60
        repeat: false
        running: pill.pickerOpen || panelWindow.launcherOpen
    }

    HyprlandFocusGrab {
        windows: [panelWindow]

        active: (pill.pickerOpen || panelWindow.launcherOpen) && !grabDelay.running

        onCleared: {
            if (pill.pickerMode !== "") {
                pill.closingPicker = true;
                closePickerContentTimer.restart();
            }

            pill.pickerMode = "";
            panelWindow.closeLauncher();
        }
    }
    Timer {
        id: closePickerContentTimer

        interval: 350
        repeat: false

        onTriggered: {
            pill.closingPicker = false;
        }
    }
Item {
    id: hoverZone
    anchors.fill: pill
    anchors.margins: -10

    HoverHandler {
        id: zoneHover
    }
}

    IslandBackground {
        id: pill

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20

        property string pickerMode: ""
        property bool pickerOpen: pickerMode !== ""
        property bool closingPicker: false
        property bool osdVisible: false
        property bool osdMuted: false
        property string osdType: ""

        property color selectedThemeColor: Colors.background
        property string selectedThemeName: "Anime"
        property string selectedThemeFolder: "anime"

        property bool expanded: pill.hovered || pickerOpen || osdVisible || panelWindow.launcherOpen

        width: panelWindow.launcherOpen ? 500 : pill.pickerMode === "power" ? 430 : pickerOpen ? 600 : osdVisible && osdType === "volume" && volumeWidget.muteOnly ? 60 : osdVisible ? 170 : pill.hovered ? 600 : 60

        height: panelWindow.launcherOpen ? 420 : pill.pickerMode === "power" ? 135 : pickerOpen ? 190 : osdVisible && osdType === "volume" && volumeWidget.muteOnly ? 25.5 : osdVisible ? 32 : pill.hovered ? 180 : 25.5
        cornerRadius: panelWindow.launcherOpen ? 24 : expanded ? 30 : height / 2

        backgroundColor: "black"
        clip: true

        function showOsd(type) {
            osdType = type;
            osdVisible = true;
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
            visible: pill.osdVisible && pill.osdType === "brightness"
            z: 20
        }

        IslandContent {
            anchors.fill: parent

            expanded: pill.expanded

            visible: pill.pickerMode === "" && !pill.osdVisible && !panelWindow.launcherVisible && !pill.closingPicker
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

        PowerMenu {
            anchors.fill: parent

            visible: pill.pickerMode === "power"
            z: 20

            onCloseRequested: {
                pill.closingPicker = true;
                closePickerContentTimer.restart();
                pill.pickerMode = "";
            }
        }

        Launcher {
            id: launcher

            anchors.fill: parent

            open: panelWindow.launcherOpen
            visible: panelWindow.launcherVisible
            z: 30

            onCloseRequested: {
                panelWindow.closeLauncher();
            }
        }
    }
}
