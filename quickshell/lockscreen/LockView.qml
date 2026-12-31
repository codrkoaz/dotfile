import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam

Item {
    id: view

    signal unlocked

    property color tint: "#58E1C8"
    property string status: ""
    property bool checking: false

    FileView {
        id: wallpaperFile
        path: Quickshell.shellDir + "/../current-wallpaper"
        blockLoading: true
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PamContext {
        id: pam

        onPamMessage: {
            if (responseRequired)
                respond(input.text);
        }

        onCompleted: result => {
            view.checking = false;

            if (result === PamResult.Success) {
                view.unlocked();
            } else {
                view.status = "wrong";
                shake.restart();
            }

            input.text = "";
        }
    }

    function submit() {
        if (checking || input.text === "")
            return;

        checking = true;
        status = "";

        if (!pam.start()) {
            checking = false;
            status = "wrong";
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#0b0b0f"
    }

    Image {
        id: wallpaper

        anchors.fill: parent
        source: "file://" + wallpaperFile.text().trim()
        fillMode: Image.PreserveAspectCrop
    }

    // Frosted glass clock
    Item {
        id: clockShape

        anchors.fill: parent
        layer.enabled: true
        visible: false

        Text {
            anchors.centerIn: parent

            text: Qt.formatDateTime(clock.date, "h:mm AP").replace(/ AM| PM/, "")
            font.family: "SF Pro Rounded"
            font.weight: Font.Black
            font.pixelSize: view.height * 0.25
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper

        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: 48
        brightness: 0.25

        maskEnabled: true
        maskSource: clockShape
    }

    Rectangle {
        anchors.fill: parent
        color: view.tint
        opacity: 0.35

        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: clockShape
        }
    }

    // Password pill
    Rectangle {
        id: pill

        property real offset: 0

        anchors.top: parent.top
        anchors.topMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: offset

        width: input.text.length === 0 ? 50 : Math.min(360, dots.width + 32)
        height: 30
        radius: 15
        color: view.status === "wrong" ? "#5a1717" : "black"
        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutBack
            }
        }

        SequentialAnimation {
            id: shake

            NumberAnimation {
                target: pill
                property: "offset"
                to: -12
                duration: 50
            }
            NumberAnimation {
                target: pill
                property: "offset"
                to: 12
                duration: 70
            }
            NumberAnimation {
                target: pill
                property: "offset"
                to: -8
                duration: 60
            }
            NumberAnimation {
                target: pill
                property: "offset"
                to: 0
                duration: 50
            }
        }

        Image {
            id: lockIcon

            anchors.centerIn: parent
            width: 15
            height: 15
            sourceSize: Qt.size(48, 48)
            source: "file://" + Quickshell.shellDir + "/../assets/icons/power-lock-symbolic.svg"
            visible: false
        }

        MultiEffect {
            anchors.fill: lockIcon
            source: lockIcon
            colorization: 1
            colorizationColor: "#f2ead8"
            visible: input.text.length === 0
        }

        Row {
            id: dots

            anchors.centerIn: parent
            spacing: 5
            opacity: view.checking ? 0.4 : 1

            Repeater {
                model: input.text.length

                Rectangle {
                    width: 7
                    height: 7
                    radius: 4
                    color: "#f2ead8"
                }
            }
        }
    }

    TextInput {
        id: input

        opacity: 0
        focus: true
        echoMode: TextInput.Password
        readOnly: view.checking

        onTextEdited: view.status = ""
        onAccepted: view.submit()
        Keys.onEscapePressed: text = ""
    }

    MouseArea {
        anchors.fill: parent
        onClicked: input.forceActiveFocus()
    }

    Component.onCompleted: input.forceActiveFocus()
}
