import QtQuick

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
            anchors.topMargin: 22
            anchors.horizontalCenter: parent.horizontalCenter

            font {
                pixelSize: 22
                weight: 650
                family: "SF Pro Display"
            }
        }
        Calendar {
            anchors.top: parent.top
            anchors.topMargin: 30
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
