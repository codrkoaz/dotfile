import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Qt.labs.folderlistmodel

Item {
    id: themes

    anchors.fill: parent
    focus: true

    signal themeSelected(string themeName, color themeColor, string themeFolder)
    signal closePicker

    property int currentIndex: 0
    property bool loadingSavedTheme: true
    property bool detailView: false
    property string searchText: ""

    property string themeFile: Quickshell.shellDir + "/settings/current-theme"

    // Five coding themes
    property var themeList: [
        {
            name: "Nord",
            folder: "nord",
            background: "#2E3440",
            colors: ["#2E3440", "#3B4252", "#434C5E", "#88C0D0", "#81A1C1", "#A3BE8C"]
        },
        {
            name: "Rosé Pine",
            folder: "rose-pine",
            background: "#232136",
            colors: ["#232136", "#2A273F", "#6E6A86", "#EB6F92", "#F6C177", "#C4A7E7"]
        },
        {
            name: "Horizon",
            folder: "horizon",
            background: "#1C1E26",
            colors: ["#1C1E26", "#2E303E", "#E95378", "#B877DB", "#FAB795", "#25B0BC"]
        },
        {
            name: "Nightfox",
            folder: "nightfox",
            background: "#192330",
            colors: ["#192330", "#CDCECF", "#719CD6", "#C94F6D", "#81B29A", "#9D79D6"]
        },
        {
            name: "Noctis",
            folder: "noctis",
            background: "#052529",
            colors: ["#052529", "#B2CACD", "#DF769B", "#49E9A6", "#16A3B6", "#7060EB"]
        }
    ]

    property var filteredThemes: themeList.filter(theme => theme.name.toLowerCase().includes(searchText.trim().toLowerCase()))

    property var selectedTheme: currentIndex >= 0 && currentIndex < themeList.length ? themeList[currentIndex] : themeList[0]

    // Switch keyboard focus between gallery and detail view
    function focusCurrentView() {
        Qt.callLater(() => {
            if (!visible)
                return;

            if (detailView)
                wallpaperPicker.forceActiveFocus();
            else
                themePicker.forceActiveFocus();
        });
    }

    // Select a theme and open its detail view
    function selectTheme(index) {
        if (index < 0 || index >= themeList.length)
            return;

        currentIndex = index;

        const selected = themeList[index];

        themeSelected(selected.name, selected.background, selected.folder);

        detailView = true;

        saveTheme.running = true;

        focusCurrentView();
    }

    function selectFilteredTheme(index) {
        if (index < 0 || index >= filteredThemes.length)
            return;

        const name = filteredThemes[index].name;

        const originalIndex = themeList.findIndex(theme => theme.name === name);

        selectTheme(originalIndex);
    }

    function filteredSelectedIndex() {
        if (currentIndex < 0 || currentIndex >= themeList.length)
            return -1;

        const name = themeList[currentIndex].name;

        return filteredThemes.findIndex(theme => theme.name === name);
    }

    function returnToGallery() {
        detailView = false;
        focusCurrentView();
    }

    // Apply selected wallpaper
    function applyWallpaper(index) {
        if (index < 0 || index >= wallpaperModel.count)
            return;

        if (wallpaperSetter.running) {
            console.log("Wallpaper process is already running");
            return;
        }

        const fileUrl = wallpaperModel.get(index, "fileUrl");

        const wallpaperPath = decodeURIComponent(fileUrl.toString().replace(/^file:\/\//, ""));

        const scriptPath = Quickshell.shellDir + "/settings/island-wallpaper-apply";

        console.log("Selected theme:", selectedTheme.name);
        console.log("Selected wallpaper:", wallpaperPath);

        wallpaperSetter.command = ["bash", scriptPath, wallpaperPath];

        wallpaperSetter.running = true;
    }

    // Load saved theme
    Process {
        id: readTheme

        command: ["cat", themes.themeFile]
        running: true

        stdout: StdioCollector {
            id: savedThemeOutput
        }

        onExited: {
            const savedName = savedThemeOutput.text.trim();

            const index = themes.themeList.findIndex(theme => theme.name === savedName);

            if (index >= 0) {
                themes.currentIndex = index;

                const selected = themes.themeList[index];

                themes.themeSelected(selected.name, selected.background, selected.folder);
            }

            themes.loadingSavedTheme = false;
        }
    }

    // Save selected theme
    Process {
        id: saveTheme

        command: ["sh", "-c", "printf '%s' \"$1\" > \"$2\"", "save-theme", themes.selectedTheme.name, themes.themeFile]

        running: false
    }

    // Wallpaper application process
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

            if (exitCode === 0)
                console.log("Wallpaper applied successfully");
        }
    }

    // Load images from the selected theme folder
    FolderListModel {
        id: wallpaperModel

        folder: Qt.resolvedUrl("../assets/wallpapers/" + themes.selectedTheme.folder)

        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]

        showDirs: false
        showFiles: true
        sortField: FolderListModel.Name

        onCountChanged: {
            wallpaperPicker.currentIndex = count > 0 ? 0 : -1;

            console.log("Loaded wallpapers for", themes.selectedTheme.name, ":", count);
        }
    }

    // Background follows the selected coding theme
    Rectangle {
        anchors.fill: parent
        radius: 30
        color: "#111111"
    }

    // =====================================
    // THEME GALLERY
    // =====================================

    Column {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 6

        visible: !themes.detailView

        // Search header
        Row {
            width: parent.width
            height: 22
            spacing: 8

            TextField {
                id: themeSearch

                width: 180
                height: 22

                placeholderText: "Search themes..."
                text: themes.searchText

                color: "white"
                placeholderTextColor: "#858585"

                font.pixelSize: 11
                verticalAlignment: TextInput.AlignVCenter

                background: Rectangle {
                    radius: 7
                    color: "transparent"
                    border.width: 0
                    border.color: "transparent"
                }

                leftPadding: 9
                rightPadding: 7

                onTextChanged: {
                    themes.searchText = text;
                }

                Keys.onDownPressed: {
                    if (themes.filteredThemes.length > 0)
                        themePicker.forceActiveFocus();
                }

                Keys.onReturnPressed: {
                    if (themes.filteredThemes.length > 0)
                        themes.selectFilteredTheme(0);
                }

                Keys.onEnterPressed: {
                    if (themes.filteredThemes.length > 0)
                        themes.selectFilteredTheme(0);
                }

                Keys.onEscapePressed: {
                    themes.closePicker();
                }
            }

            Item {
                width: parent.width - 250
                height: 1
            }

            Text {
                text: (themePicker.currentIndex + 1) + " / " + themes.filteredThemes.length

                color: "#888888"
                font.pixelSize: 9

                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Theme cards
        ListView {
            id: themePicker

            width: parent.width
            height: 75

            orientation: ListView.Horizontal
            spacing: 10
            clip: true

            model: themes.filteredThemes

            focus: !themes.detailView
            enabled: !themes.detailView

            currentIndex: {
                const selectedIndex = themes.filteredSelectedIndex();

                if (selectedIndex >= 0)
                    return selectedIndex;

                return count > 0 ? 0 : -1;
            }

            delegate: Item {
                required property var modelData
                required property int index

                width: 100
                height: 75

                property bool selected: themes.currentIndex >= 0 && themes.currentIndex < themes.themeList.length && themes.themeList[themes.currentIndex].name === modelData.name

                Rectangle {
                    anchors.centerIn: parent

                    width: selected ? 100 : 92
                    height: selected ? 75 : 67

                    radius: selected ? 12 : 9

                    color: "#202020"

                    border.width: selected ? 1.5 : 1
                    border.color: selected ? "#8ad7e8" : "#444444"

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

                    Column {
                        anchors.centerIn: parent
                        spacing: 9

                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 4

                            Repeater {
                                model: modelData.colors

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

                            text: modelData.name
                            color: "white"

                            font.pixelSize: 10
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }

                Rectangle {
                    visible: selected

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

                    onClicked: {
                        themePicker.currentIndex = index;
                        themes.selectFilteredTheme(index);
                    }
                }
            }

            Keys.onLeftPressed: {
                if (currentIndex > 0) {
                    currentIndex--;
                    themes.currentIndex = themes.themeList.indexOf(themes.filteredThemes[currentIndex]);
                }
            }

            Keys.onRightPressed: {
                if (currentIndex < count - 1) {
                    currentIndex++;
                    themes.currentIndex = themes.themeList.indexOf(themes.filteredThemes[currentIndex]);
                }
            }

            Keys.onReturnPressed: {
                themes.selectTheme(themes.currentIndex);
            }

            Keys.onEnterPressed: {
                themes.selectTheme(themes.currentIndex);
            }
            // Gallery footer
            Row {
                width: parent.width
                height: 16

                Text {
                    anchors.verticalCenter: parent.verticalCenter

                    text: themes.selectedTheme.name

                    color: "#888888"
                    font.pixelSize: 9
                }

                Item {
                    width: parent.width - 180
                    height: 1
                }
            }
        }
    }
    // =====================================
    // SELECTED THEME DETAIL
    // =====================================

    Column {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 5

        visible: themes.detailView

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
                    color: "white"
                    font.pixelSize: 10
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        themes.returnToGallery();
                    }
                }
            }

            Text {
                width: parent.width - 65
                height: parent.height

                text: themes.selectedTheme.name

                color: "white"
                font.pixelSize: 13
                font.bold: true

                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
        }

        // Six-color palette
        Row {
            width: parent.width
            height: 22
            spacing: 9

            Repeater {
                model: themes.selectedTheme.colors

                Rectangle {
                    required property string modelData

                    width: 18
                    height: 18
                    radius: 9

                    color: modelData

                    anchors.verticalCenter: parent.verticalCenter
                    border.width: 0
                }
            }
        }

        // Theme wallpapers
        ListView {
            id: wallpaperPicker

            width: parent.width
            height: 75

            orientation: ListView.Horizontal
            spacing: 12
            clip: true
            interactive: true

            model: wallpaperModel

            focus: themes.detailView
            enabled: themes.detailView

            currentIndex: wallpaperModel.count > 0 ? 0 : -1

            function applyCurrent() {
                themes.applyWallpaper(currentIndex);
            }

            Keys.onLeftPressed: {
                if (currentIndex > 0)
                    decrementCurrentIndex();
            }

            Keys.onRightPressed: {
                if (currentIndex < count - 1)
                    incrementCurrentIndex();
            }

            Keys.onReturnPressed: {
                applyCurrent();
            }

            Keys.onEnterPressed: {
                applyCurrent();
            }

            Keys.onEscapePressed: {
                themes.returnToGallery();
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
                        themes.applyWallpaper(index);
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

                text: wallpaperPicker.currentItem ? wallpaperPicker.currentItem.fileName : wallpaperModel.count === 0 ? "No wallpapers in this theme folder" : ""

                color: "#888888"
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

                text: wallpaperModel.count > 0 ? (wallpaperPicker.currentIndex + 1) + " / " + wallpaperModel.count + "  ·  Enter to apply" : "0 wallpapers"

                color: "#888888"
                font.pixelSize: 9
            }
        }
    }

    // Transfer focus whenever the view changes
    onDetailViewChanged: {
        focusCurrentView();
    }

    onVisibleChanged: {
        if (visible)
            focusCurrentView();
    }

    Component.onCompleted: {
        console.log("Theme picker loaded");
    }
}
