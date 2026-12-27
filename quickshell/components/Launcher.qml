
import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls

Item {
    id: launcher

    anchors.fill: parent

    property bool open: false

    signal closeRequested

    visible: open

    property var apps: DesktopEntries.applications.values
        .filter(app => app.name.toLowerCase().includes(search.text.toLowerCase()))
        .sort((a, b) => a.name.localeCompare(b.name))

    function launch(app) {
        app.execute();
        closeRequested();
    }

    onOpenChanged: {
        if (open) {
            search.text = "";
            list.currentIndex = 0;
            search.forceActiveFocus();
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: "black"
        border.color: "#2a2b36"

        TextField {
            id: search

            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 18
            }

            placeholderText: "choose app..."
            color: "white"

            background: Rectangle {
                radius: 10
                color: "#1f2029"
            }

            font.family: "SF Compact Text"
            font.weight: 600
            font.pixelSize: 16
            padding: 10

            onTextChanged: list.currentIndex = 0

            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onEscapePressed: launcher.closeRequested()

            onAccepted: {
                if (launcher.apps.length > 0)
                    launcher.launch(launcher.apps[list.currentIndex]);
            }
        }

        ListView {
            id: list

            anchors {
                top: search.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                margins: 12
            }

            clip: true
            model: launcher.apps

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: ListView.view.width
                height: 44
                radius: 10

                color: ListView.isCurrentItem
                    ? "#2a2b36"
                    : "transparent"

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12

                    IconImage {
                        implicitSize: 20
                        source: Quickshell.iconPath(
                            modelData.icon,
                            "application-x-executable"
                        )
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.name
                        color: "white"
                        font.family: "SF Compact Text"
                        font.weight: 500
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true

                    onEntered: list.currentIndex = index
                    onClicked: launcher.launch(modelData)
                }
            }
        }
    }
}
