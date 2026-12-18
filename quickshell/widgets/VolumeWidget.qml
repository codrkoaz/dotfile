
import QtQuick
import Quickshell
import Quickshell.Io
import "../settings"

Row {
    id: volumeWidget

    property int value: 0
    property bool muted: false
    property bool muteOnly: false

    width: muteOnly ? 65 : 139
    height: 30
    spacing: muteOnly ? 0 : 8
    clip: true

    Behavior on width {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Behavior on spacing {
        NumberAnimation {
            duration: 200
        }
    }

    function showMuteOnly() {
        muteOnly = true;
    }

    function showNormalVolume() {
        muteOnly = false;
    }

    Process {
        id: volumeReader

        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        running: true

        stdout: StdioCollector {
            id: volumeOutput
        }

        onExited: {
            const latest = volumeOutput.text.trim();
            const match = latest.match(/Volume:\s*([0-9.]+)/);

            volumeWidget.muted = latest.includes("[MUTED]");

            if (match) {
                volumeWidget.value = Math.round(
                    Math.min(1, Number(match[1])) * 100
                );
            }
        }
    }

    Timer {
        interval: 500
        repeat: true
        running: true

        onTriggered: {
            if (!volumeReader.running)
                volumeReader.running = true;
        }
    }

// ICONS
Item {
    width: volumeWidget.muteOnly ? 65 : 18
    height: 30

    Behavior on width {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Image {
        width: 18
        height: 18
        anchors.centerIn: parent
        source: Qt.resolvedUrl("../assets/icons/audio-volume-muted-symbolic.svg")
        visible: volumeWidget.muteOnly
        fillMode: Image.PreserveAspectFit
    }

    Image {
        width: 18
        height: 18
        anchors.centerIn: parent
        source: Qt.resolvedUrl("../assets/icons/audio-volume-low-symbolic.svg")
        visible: !volumeWidget.muteOnly && volumeWidget.value <= 30
        fillMode: Image.PreserveAspectFit
    }

    Image {
        width: 18
        height: 18
        anchors.centerIn: parent
        source: Qt.resolvedUrl("../assets/icons/audio-volume-medium-symbolic.svg")
        visible: !volumeWidget.muteOnly &&
                 volumeWidget.value > 30 &&
                 volumeWidget.value <= 65
        fillMode: Image.PreserveAspectFit
    }

    Image {
        width: 18
        height: 18
        anchors.centerIn: parent
        source: Qt.resolvedUrl("../assets/icons/audio-volume-high-symbolic.svg")
        visible: !volumeWidget.muteOnly && volumeWidget.value > 65
        fillMode: Image.PreserveAspectFit
    }
}
    // VOLUME BAR
    Rectangle {
        width: volumeWidget.muteOnly ? 0 : 75
        height: 4
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Colors.surface
        clip: true
        opacity: volumeWidget.muteOnly ? 0 : 1

        Behavior on width {
            NumberAnimation {
                duration: 10
                easing.type: Easing.OutCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }

        Rectangle {
            width: parent.width * volumeWidget.value / 100
            height: parent.height
            radius: 2
            color: Colors.accent

            Behavior on width {
                NumberAnimation {
                    duration: 150
                }
            }
        }
    }

    // PERCENTAGE
    Text {
        width: volumeWidget.muteOnly ? 0 : 30
        height: 20
        text: volumeWidget.value + "%"
        color: Colors.foreground
        font.pixelSize: 10
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        opacity: volumeWidget.muteOnly ? 0 : 1
        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }
    }
}
