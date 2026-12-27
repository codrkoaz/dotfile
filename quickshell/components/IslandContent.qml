
import QtQuick
import "../settings"

Item {
    id: islandContent

    anchors.fill: parent

    property bool expanded: false

    visible: expanded

    Item {
        id: leftContent

        anchors.left: parent.left
        anchors.top: parent.top

        width: parent.width / 2
        height: parent.height
    }

    Item {
        id: rightContent

        anchors.right: parent.right
        anchors.top: parent.top

        width: parent.width / 2
        height: parent.height

        Clock {
            anchors.top: parent.top
            anchors.topMargin: 35   
            anchors.horizontalCenter: parent.horizontalCenter

            font {
                pixelSize: 26
                weight: 650
                family: "SF Pro Display"
            }
        }

        Calendar {
            anchors.top: parent.top
            anchors.topMargin: 50
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
