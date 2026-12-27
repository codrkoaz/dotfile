
import QtQuick
import Quickshell.Widgets
import "../settings"

Item {
    id: detail

    anchors.fill: parent

    property var themeData: null
    property var wallpaperModel: null

    signal backRequested
    signal wallpaperSelected(int index)

    function focusWallpapers() {
        wallpaperPicker.forceActiveFocus();
    }

    function resetSelection() {
        wallpaperPicker.currentIndex = wallpaperPicker.count > 0 ? 0 : -1;
    }

    Column {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 5

        // Header and Back button
        Row {
            width: parent.width
            height: 20
            spacing: 10

            Rectangle {
                width: 45
                height: 20
                radius: 6
                color: "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "‹"
                    color: Colors.foreground
                    font.pixelSize: 10
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: detail.backRequested()
                }
            }

            Text {
                width: parent.width - 65
                height: parent.height

                text: detail.themeData ? detail.themeData.name : ""

                color: Colors.foreground
                font.pixelSize: 13
                font.bold: true

                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
        }

        // Wallpaper thumbnails
        ListView {
            id: wallpaperPicker

            width: parent.width
            height: 75

            orientation: ListView.Horizontal
            spacing: 12
            clip: true

            model: detail.wallpaperModel

            currentIndex: count > 0 ? 0 : -1

            function applyCurrent() {
                if (currentIndex >= 0)
                    detail.wallpaperSelected(currentIndex);
            }

            Keys.onLeftPressed: {
                if (currentIndex > 0)
                    decrementCurrentIndex();
            }

            Keys.onRightPressed: {
                if (currentIndex < count - 1)
                    incrementCurrentIndex();
            }

            Keys.onReturnPressed: applyCurrent()
            Keys.onEnterPressed: applyCurrent()
            Keys.onEscapePressed: detail.backRequested()

            delegate: Item {
                required property string fileName
                required property url fileUrl
                required property int index

                width: 110
                height: 75

                property bool isCurrent: wallpaperPicker.currentIndex === index

                ClippingRectangle {
                    anchors.centerIn: parent

                    width: isCurrent ? 110 : 100
                    height: isCurrent ? 75 : 67

                    radius: isCurrent ? 12 : 9
                    color: Colors.surface

                    Image {
                        anchors.fill: parent
                        source: fileUrl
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
                    visible: isCurrent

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

                    onClicked: {
                        wallpaperPicker.currentIndex = index;
                        detail.wallpaperSelected(index);
                    }
                }
            }
        }

        // Wallpaper information
        Row {
            width: parent.width
            height: 16

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: wallpaperPicker.currentItem
                    ? wallpaperPicker.currentItem.fileName
                    : detail.wallpaperModel && detail.wallpaperModel.count === 0
                        ? "No wallpapers in this theme folder"
                        : ""

                color: Colors.muted
                font.pixelSize: 9
                elide: Text.ElideRight
                width: 300
            }

            Item {
                width: parent.width - 380
                height: 1
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: wallpaperPicker.count > 0
                    ? (wallpaperPicker.currentIndex + 1)
                        + " / " + wallpaperPicker.count
                        + "  ·  Enter to apply"
                    : "0 wallpapers"

                color: Colors.muted
                font.pixelSize: 9
            }
        }
    }

    onVisibleChanged: {
        if (visible)
            wallpaperPicker.forceActiveFocus();
    }
}
