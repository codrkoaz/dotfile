
import QtQuick
import "../settings"

Rectangle {
    id: background

    property real cornerRadius: 14
    radius: cornerRadius

    property color backgroundColor: "black"
    property real backgroundOpacity: 1

    property bool hovered: hover.hovered

    color: Qt.rgba(
        backgroundColor.r,
        backgroundColor.g,
        backgroundColor.b,
        backgroundOpacity
    )

    clip: true

    HoverHandler {
        id: hover
    }

    property string pickerMode: ""
}
