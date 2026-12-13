import QtQuick
import QtQuick.Controls

Item {
    id: gallery

    anchors.fill: parent

    property var themes: []
    property int currentIndex: 0
    property string searchText: ""

    signal themeSelected(int index)
    signal closePicker

    property var filteredThemes: themes.filter(theme => theme.name.toLowerCase().includes(searchText.trim().toLowerCase()))
    function focusGallery() {
        themeSearch.forceActiveFocus();
    }
    function filteredSelectedIndex() {
        if (currentIndex < 0 || currentIndex >= themes.length)
            return -1;

        const name = themes[currentIndex].name;
        return filteredThemes.findIndex(theme => theme.name === name);
    }

    Column {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 30
        anchors.bottomMargin: 18
        spacing: 10

        Row {
            width: parent.width
            height: 22
            spacing: 8

            TextField {
                id: themeSearch

                width: 180
                height: 22

                placeholderText: "Search themes..."
                text: gallery.searchText

                color: "white"
                placeholderTextColor: "#858585"

                font.pixelSize: 11
                verticalAlignment: TextInput.AlignVCenter

                background: Rectangle {
                    radius: 7
                    color: "transparent"
                    border.width: 0
                }

                leftPadding: 9
                rightPadding: 7

                onTextChanged: gallery.searchText = text

                Keys.onDownPressed: {
                    if (gallery.filteredThemes.length > 0)
                        themePicker.forceActiveFocus();
                }

                Keys.onReturnPressed: {
                    if (gallery.filteredThemes.length > 0)
                        gallery.themeSelected(0);
                }

                Keys.onEnterPressed: {
                    if (gallery.filteredThemes.length > 0)
                        gallery.themeSelected(0);
                }

                Keys.onEscapePressed: gallery.closePicker()
            }

            Item {
                width: parent.width - 250
                height: 1
            }

            Text {
                text: (themePicker.currentIndex + 1) + " / " + gallery.filteredThemes.length
                color: "#888888"
                font.pixelSize: 9
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        ListView {
            id: themePicker

            width: parent.width
            height: 86

            orientation: ListView.Horizontal
            spacing: 10
            clip: true

            model: gallery.filteredThemes

            focus: true

            currentIndex: {
                const selected = gallery.filteredSelectedIndex();
                return selected >= 0 ? selected : (count > 0 ? 0 : -1);
            }

            delegate: ThemeCard {
                required property var modelData
                required property int index

                themeData: modelData
                themeIndex: index

                selected: gallery.currentIndex >= 0 && gallery.currentIndex < gallery.themes.length && gallery.themes[gallery.currentIndex].name === modelData.name

                onActivated: index => gallery.themeSelected(index)
            }

            Keys.onLeftPressed: {
                if (currentIndex > 0) {
                    currentIndex--;
                    gallery.currentIndex = gallery.themes.findIndex(theme => theme.name === gallery.filteredThemes[currentIndex].name);
                }
            }

            Keys.onRightPressed: {
                if (currentIndex < count - 1) {
                    currentIndex++;
                    gallery.currentIndex = gallery.themes.findIndex(theme => theme.name === gallery.filteredThemes[currentIndex].name);
                }
            }

            Keys.onReturnPressed: {
                gallery.themeSelected(gallery.currentIndex);
            }

            Keys.onEnterPressed: {
                gallery.themeSelected(gallery.currentIndex);
            }
        }

        Row {
            width: parent.width
            height: 16

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: gallery.currentIndex >= 0 && gallery.currentIndex < gallery.themes.length ? gallery.themes[gallery.currentIndex].name : ""

                color: "#888888"
                font.pixelSize: 9
            }
        }
    }

    Component.onCompleted: themeSearch.forceActiveFocus()
}
