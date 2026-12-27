import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Qt.labs.folderlistmodel
import "../settings"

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

    property var themeList: [
        {
            name: "Nord",
            folder: "nord",
            background: "#2E3440",
            surface: "#3B4252",
            accent: "#D8DEE9",
            foreground: "#ECEFF4",
            muted: "#4C566A",
            colors: ["#2E3440", "#3B4252", "#434C5E", "#D8DEE9", "#E5E9F0", "#ECEFF4"]
        },
        {
            name: "Rosé Pine",
            folder: "rose-pine",
            background: "#E3E1E6",
            surface: "#595269",
            accent: "#B781D1",
            foreground: "#312441",
            muted: "#9893A5",
            colors: ["#E3E1E6", "#595269", "#B781D1", "#C26774", "#312441", "#9893A5"]
        },
        {
            name: "Everforest",
            folder: "everforest",
            background: "#333C43",
            surface: "#3A454A",
            accent: "#A7C080",
            foreground: "#D3C6AA",
            muted: "#83C092",
            colors: ["#333C43", "#3A454A", "#D3C6AA", "#A7C080", "#83C092", "#7FBBB3"]
        },
        {
            name: "Anime",
            folder: "anime",
            background: "#17152B",
            surface: "#29244A",
            accent: "#B58CFF",
            foreground: "#FFD6A5",
            muted: "#72DDF7",
            colors: ["#17152B", "#29244A", "#FF8FB1", "#B58CFF", "#72DDF7", "#FFD6A5"]
        },
        {
            name: "Gruvbox",
            folder: "gruvbox-material",
            background: "#282828",
            surface: "#32302F",
            accent: "#A9B665",
            foreground: "#D8A657",
            muted: "#EA6962",
            colors: ["#282828", "#32302F", "#45403D", "#A9B665", "#D8A657", "#EA6962"]
        },
        {
            name: "Catppuccin",
            folder: "catppuccin",
            background: "#1E1E2E",
            surface: "#313244",
            accent: "#B4BEFE",
            foreground: "#F5C2E7",
            muted: "#89B4FA",
            colors: ["#1E1E2E", "#313244", "#45475A", "#B4BEFE", "#F5C2E7", "#89B4FA"]
        }
    ]
    property var filteredThemes: themeList.filter(theme => theme.name.toLowerCase().includes(searchText.trim().toLowerCase()))

    property var selectedTheme: currentIndex >= 0 && currentIndex < themeList.length ? themeList[currentIndex] : themeList[0]

    function focusCurrentView() {
        Qt.callLater(() => {
            if (!visible)
                return;

            if (detailView)
                wallpaperPicker.forceActiveFocus();
            else
                themeGallery.focusGallery();
        });
    }

    function selectTheme(index) {
        if (index < 0 || index >= themeList.length)
            return;

        currentIndex = index;

        const selected = themeList[index];

        Colors.applyTheme(selected);

        themeSelected(selected.name, selected.background, selected.folder);

        detailView = true;

        saveTheme.running = true;
        desktopThemeSetter.running = true;

        focusCurrentView();
    }

    function selectFilteredTheme(index) {
        if (index < 0 || index >= filteredThemes.length)
            return;

        const name = filteredThemes[index].name;

        const originalIndex = themeList.findIndex(theme => theme.name === name);

        if (originalIndex >= 0)
            selectTheme(originalIndex);
    }

    function returnToGallery() {
        detailView = false;
        focusCurrentView();
    }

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

                Colors.applyTheme(selected);

                themes.themeSelected(selected.name, selected.background, selected.folder);

                // Restore matching Hyprland window borders
                desktopThemeSetter.command = ["bash", Quickshell.shellDir + "/settings/island-themes-apply", selected.name];

                desktopThemeSetter.running = true;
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

    // Apply desktop theme
    Process {
        id: desktopThemeSetter

        command: ["bash", Quickshell.shellDir + "/settings/island-themes-apply", themes.selectedTheme.name]

        running: false
    }
    // Apply wallpaper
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

    // Wallpaper folder model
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

    // Background
    Rectangle {
        anchors.fill: parent
        radius: 30
        color: "#111111"
    }

    // =====================================
    // THEME GALLERY
    // =====================================

    ThemeGallery {
        id: themeGallery

        anchors.fill: parent

        visible: !themes.detailView

        themes: themes.themeList
        currentIndex: themes.currentIndex
        searchText: themes.searchText

        onSearchTextChanged: {
            themes.searchText = searchText;
        }

        onThemeSelected: index => {
            themes.selectFilteredTheme(index);
        }

        onClosePicker: {
            themes.closePicker();
        }
    }

    // =====================================
    // WALLPAPER GALLERY
    // =====================================

    Column {
        anchors.fill: parent

        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 14
        anchors.bottomMargin: 14

        spacing: 8

        visible: themes.detailView

        // Header
        Row {
            width: parent.width
            height: 22

            Text {
                text: "Wallpaper"

                color: "white"
                font.pixelSize: 13
                font.bold: true

                anchors.verticalCenter: parent.verticalCenter
            }

            Item {
                width: parent.width - 100
                height: 1
            }

            Text {
                text: themes.selectedTheme.name

                color: "#888888"
                font.pixelSize: 9

                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Wallpaper thumbnails
        ListView {
            id: wallpaperPicker

            width: parent.width
            height: 86

            orientation: ListView.Horizontal
            spacing: 12
            clip: true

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

            Keys.onReturnPressed: applyCurrent()
            Keys.onEnterPressed: applyCurrent()

            Keys.onEscapePressed: {
                themes.returnToGallery();
            }

            delegate: Item {
                required property string fileName
                required property url fileUrl
                required property int index

                width: 135
                height: 86

                property bool isCurrent: wallpaperPicker.currentIndex === index

                ClippingRectangle {
                    anchors.centerIn: parent

                    width: isCurrent ? 145 : 135
                    height: isCurrent ? 86 : 76

                    radius: isCurrent ? 12 : 9
                    color: "#1b1b1b"

                    Image {
                        anchors.fill: parent

                        source: fileUrl
                        fillMode: Image.PreserveAspectCrop

                        asynchronous: true
                        cache: true
                        sourceSize.width: 300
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

                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        wallpaperPicker.currentIndex = index;
                        themes.applyWallpaper(index);
                    }
                }
            }
        }

        // Footer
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

                text: wallpaperModel.count > 0 ? (wallpaperPicker.currentIndex + 1) + "/" + wallpaperModel.count + "  ·  Enter to apply" : "0 wallpapers"

                color: "#888888"
                font.pixelSize: 9
            }
        }
    }

    onDetailViewChanged: focusCurrentView()

    onVisibleChanged: {
        if (visible)
            focusCurrentView();
    }

    Component.onCompleted: {
        console.log("Theme picker loaded");
    }
}
