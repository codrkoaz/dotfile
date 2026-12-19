import QtQuick
import "../settings"

Rectangle {
    id: background

    width: parent.width
    height: parent.height

    property real cornerRadius: 14
    radius: cornerRadius

    property color backgroundColor: Colors.background
    property real backgroundOpacity: 1

    color: Qt.rgba(backgroundColor.r, backgroundColor.g, backgroundColor.b, backgroundOpacity)

    clip: true

    property string pickerMode: ""
}
