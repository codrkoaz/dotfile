import QtQuick

Item {
    id: card

    width: 135
    height: 86

    property var themeData
    property int themeIndex: 0
    property bool selected: false

    signal activated(int index)

    Rectangle {
        anchors.centerIn: parent

        width: card.selected ? 145 : 135
        height: card.selected ? 86 : 76

        radius: card.selected ? 12 : 9

        color: "#202020"

        border.width: card.selected ? 1.5 : 1
        border.color: card.selected ? "#8ad7e8" : "#444444"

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

        Behavior on height {
            NumberAnimation {
                duration: 100
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 10

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4

                Repeater {
                    model: card.themeData ? card.themeData.colors : []

                    Rectangle {
                        required property string modelData

                        width: 11
                        height: 11
                        radius: 6
                        color: modelData
                        border.width: 0
                    }
                }
            }

            Text {
                width: 100
                text: card.themeData ? card.themeData.name : ""
                color: "white"
                font.pixelSize: 10
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
    }

    Rectangle {
        visible: card.selected
        width: 9
        height: 9
        radius: 5
        color: "#8ad7e8"
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 4
        anchors.rightMargin: 4
        z: 2
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: card.activated(card.themeIndex)
    }
}
