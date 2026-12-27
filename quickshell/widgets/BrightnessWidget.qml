import QtQuick
import Quickshell
import Quickshell.Io
import "../settings"

Row {
    id: brightnessWidget

    property int value: 0

    width: 139
    height: 20
    spacing: 8

    Process {
        id: brightnessReader

        command: ["brightnessctl", "-m"]
        running: true

        stdout: StdioCollector {
            id: brightnessOutput
        }

        onExited: {
            const match = brightnessOutput.text.match(/,(\d+)%/);

            if (match)
                brightnessWidget.value = Number(match[1]);
        }
    }

    Timer {
        interval: 300
        repeat: true
        running: true

        onTriggered: {
            if (!brightnessReader.running)
                brightnessReader.running = true;
        }
    }

    // BRIGHTNESS ICON
    Image {
        id: brightnessIcon

        width: 18
        height: 18
        anchors.verticalCenter: parent.verticalCenter

        source: Qt.resolvedUrl("../assets/icons/brightness-high-symbolic.svg")
        fillMode: Image.PreserveAspectFit
        visible: true

        // SVG uses currentColor replacement through ColorOverlay if needed.
    }

    // BRIGHTNESS BAR
    Rectangle {
        width: 75
        height: 4
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Colors.surface
        clip: true

        Rectangle {
            width: parent.width * brightnessWidget.value / 100
            height: parent.height
            radius: 2
            color: Colors.accent

            Behavior on width {
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    // PERCENTAGE
    Text {
        width: 30
        height: 20

        text: brightnessWidget.value + "%"

        color: Colors.foreground
        font.pixelSize: 10
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
}
