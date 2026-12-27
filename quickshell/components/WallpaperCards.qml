import QtQuick
import Quickshell.Widgets
import "../settings"

Item {
    id: card

    width: 110
    height: 75

    property url imageSource
    property string fileName: ""
    property bool selected: false

    signal activated

    ClippingRectangle {
        anchors.centerIn: parent

        width: card.selected ? 110 : 100
        height: card.selected ? 75 : 67

        radius: card.selected ? 12 : 9
        color: Colors.surface

        Image {
            anchors.fill: parent

            source: card.imageSource
            fillMode: Image.PreserveAspectCrop

            asynchronous: true
            cache: true
            sourceSize.width: 240
        }

        Behavior on width {
            NumberAnimation {
                duration: 100
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: 100
            }
        }
    }

    Rectangle {
        visible: card.selected

        width: 9
        height: 9
        radius: 5
        color: Colors.accent

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 5
        anchors.rightMargin: 5

        z: 2
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: card.activated()
    }
}
