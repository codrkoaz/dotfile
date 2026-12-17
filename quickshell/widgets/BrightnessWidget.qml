
import QtQuick
import Quickshell.Widgets
import "../settings"
import "../widgets"

Row {
    id: brightnessWidget

    property int value: 0

    width: 139
    height: 20
    spacing: 8

    IconImage {
        width: 18
        height: 18
        anchors.verticalCenter: arent.verticalCenter
        source: "image://icon/display-brightness"
    }

    Rectangle {
        width: 75
        height: 4
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Colors.surface

        Rectangle {
            width: parent.width
                * Math.max(0, Math.min(100, brightnessWidget.value)) / 100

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
