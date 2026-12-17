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
        themePicker.forceActiveFocus();
    }

    function filteredSelectedIndex() {
        if (currentIndex < 0 || currentIndex >= themes.length)
            return -1;

        const name = themes[currentIndex].name;

        return filteredThemes.findIndex(theme => theme.name === name);
    }

    function moveSelection(direction) {
        if (filteredThemes.length === 0)
            return;

        let next = themePicker.currentIndex + direction;

        if (next < 0 || next >= filteredThemes.length)
            return;

        themePicker.currentIndex = next;

        const selectedTheme = filteredThemes[next];
        gallery.currentIndex = themes.findIndex(theme => theme.name === selectedTheme.name);
    }

    Column {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 22
        anchors.bottomMargin: 14
        spacing: 8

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

                onTextChanged: {
                    gallery.searchText = text;

                    themePicker.currentIndex = gallery.filteredSelectedIndex() >= 0 ? gallery.filteredSelectedIndex() : (gallery.filteredThemes.length > 0 ? 0 : -1);
                }
                Keys.onLeftPressed: {
                    gallery.moveSelection(-1);
                }

                Keys.onRightPressed: {
                    gallery.moveSelection(1);
                }
                Keys.onReturnPressed: {
                    if (gallery.filteredThemes.length > 0)
                        gallery.themeSelected(themePicker.currentIndex);
                }

                Keys.onEnterPressed: {
                    if (gallery.filteredThemes.length > 0)
                        gallery.themeSelected(themePicker.currentIndex);
                }

                Keys.onEscapePressed: gallery.closePicker()
            }

            Text {
                text: (themePicker.currentIndex + 1) + " / " + gallery.filteredThemes.length

                color: "#888888"
                font.pixelSize: 9

                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 4
            }
        }

        ListView {
            id: themePicker

            width: parent.width
            height: 86

            orientation: ListView.Horizontal
            spacing: 12
            clip: true

            model: gallery.filteredThemes

            focus: false
            keyNavigationEnabled: false

            currentIndex: count > 0 ? 0 : -1

            delegate: ThemeCard {
                required property var modelData
                required property int index

                themeData: modelData
                themeIndex: index

                selected: gallery.currentIndex >= 0 && gallery.currentIndex < gallery.themes.length && gallery.themes[gallery.currentIndex].name === modelData.name

                onActivated: index => {
                    themePicker.currentIndex = index;
                    gallery.themeSelected(index);
                }
            }

            Keys.onLeftPressed: {
                gallery.moveSelection(-1);
            }

            Keys.onRightPressed: {
                gallery.moveSelection(1);
            }

            Keys.onReturnPressed: {
                if (currentIndex >= 0)
                    gallery.themeSelected(currentIndex);
            }

            Keys.onEnterPressed: {
                if (currentIndex >= 0)
                    gallery.themeSelected(currentIndex);
            }

            Keys.onEscapePressed: {
                themeSearch.forceActiveFocus();
            }
        }
        Keys.onDownPressed: {
            if (gallery.filteredThemes.length > 0) {
                themePicker.forceActiveFocus();
            }
        }
        Component.onCompleted: themeSearch.forceActiveFocus()
    }

    Component.onCompleted: themePicker.forceActiveFocus()
}
