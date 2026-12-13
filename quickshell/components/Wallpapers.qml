import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Qt.labs.folderlistmodel

Item {
    id: wallpaper

    anchors.fill: parent

    // Selected theme folder
    property string themeFolder: "midnight"

    // Run the wallpaper script
    Process {
        id: wallpaperSetter

        running: false

        stdout: StdioCollector {
            id: wallpaperOutput
        }

        stderr: StdioCollector {
            id: wallpaperError
        }

        onExited: (exitCode, exitStatus) => {
            console.log("Wallpaper exit code:", exitCode);
            console.log("Wallpaper output:", wallpaperOutput.text);
            console.log("Wallpaper error:", wallpaperError.text);

            if (exitCode === 0) {
                console.log("Wallpaper applied successfully");
            }
        }
    }

    // Apply selected wallpaper
    function applyWallpaper(index) {
        console.log("Wallpaper clicked:", index);

        if (index < 0 || index >= wallpaperModel.count) {
            console.log("Invalid wallpaper index:", index);
            return;
        }

        if (wallpaperSetter.running) {
            console.log("Wallpaper process is already running");
            return;
        }

        const fileUrl = wallpaperModel.get(index, "fileUrl");
        const wallpaperPath = decodeURIComponent(fileUrl.toString().replace(/^file:\/\//, ""));

        const scriptPath = Quickshell.shellDir + "/settings/island-wallpaper-apply";

        console.log("Selected wallpaper:", wallpaperPath);
        console.log("Launching script:", scriptPath);

        wallpaperSetter.command = ["bash", scriptPath, wallpaperPath];

        wallpaperSetter.running = true;
    }

    // Background
    Rectangle {
        anchors.fill: parent
        color: "black"
        radius: 30
        z: -1
    }

    // Load wallpapers from the selected theme folder
    FolderListModel {
        id: wallpaperModel

        folder: Qt.resolvedUrl("../assets/wallpapers/" + wallpaper.themeFolder)

        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]

        showDirs: false
        showFiles: true
        sortField: FolderListModel.Name

        onStatusChanged: {
            console.log("Wallpaper model status:", status);
            console.log("Wallpaper folder:", folder);
        }

        onCountChanged: {
            console.log("Wallpaper count updated:", count);

            if (count > 0) {
                wallpaperPicker.currentIndex = 0;
            } else {
                wallpaperPicker.currentIndex = -1;
            }
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8

        // Header
        Row {
            width: parent.width
            height: 16

            Text {
                text: wallpaper.themeFolder.charAt(0).toUpperCase() + wallpaper.themeFolder.slice(1) + " Wallpapers"

                color: "white"
                font.pixelSize: 12

                anchors.verticalCenter: parent.verticalCenter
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
            interactive: true

            model: wallpaperModel
            currentIndex: wallpaperModel.count > 0 ? 0 : -1

            focus: true

            function applyCurrent() {
                wallpaper.applyWallpaper(currentIndex);
            }

            Keys.onLeftPressed: {
                decrementCurrentIndex();
            }

            Keys.onRightPressed: {
                incrementCurrentIndex();
            }

            Keys.onReturnPressed: {
                applyCurrent();
            }

            Keys.onEnterPressed: {
                applyCurrent();
            }

            Keys.onEscapePressed: {
                wallpaper.parent.pickerMode = "";
            }

            onVisibleChanged: {
                if (visible) {
                    forceActiveFocus();
                }
            }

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
                    color: "#1b1b1b"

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

                    color: "#8ad7e8"

                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.topMargin: 5
                    anchors.rightMargin: 5

                    z: 2
                }

                MouseArea {
                    anchors.fill: parent

                    onClicked: {
                        wallpaperPicker.currentIndex = index;
                        wallpaper.applyWallpaper(index);
                    }
                }
            }
        }

        // Selected wallpaper information
        Row {
            width: parent.width
            height: 16

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: wallpaperPicker.currentItem ? wallpaperPicker.currentItem.fileName : ""

                color: "#888888"
                font.pixelSize: 9
                elide: Text.ElideRight
                width: 130
            }

            Item {
                width: parent.width - 180
                height: 1
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: (wallpaperPicker.currentIndex + 1) + " / " + wallpaperPicker.count + "  ·  Enter to apply"

                color: "#888888"
                font.pixelSize: 9
            }
        }
    }

    Component.onCompleted: {
        console.log("Wallpaper folder:", wallpaperModel.folder);
        console.log("Wallpaper count:", wallpaperModel.count);
    }
}
