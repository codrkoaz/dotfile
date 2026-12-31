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
    property bool unlocking: false

    // Let the animation finish before closing
    Timer {
        id: unlockTimer
        interval: 650
        onTriggered: view.unlocked()
    }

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
                view.unlocking = true;
                unlockTimer.start();
            } else {
                view.status = "wrong";
                shake.restart();
            }

            input.text = "";
        }
    }

    function submit() {
        if (checking || unlocking || input.text === "")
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

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: view.unlocking ? 0 : 0.35

        Behavior on opacity {
            NumberAnimation {
                duration: 500
            }
        }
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

            anchors.verticalCenterOffset: view.unlocking ? 32.75 - view.height / 2 : 0
            scale: view.unlocking ? 14 / font.pixelSize : 1

            Behavior on anchors.verticalCenterOffset {
                NumberAnimation {
                    duration: 450
                    easing.type: Easing.InOutCubic
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: 450
                    easing.type: Easing.InOutCubic
                }
            }
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper

        autoPaddingEnabled: false
        opacity: view.unlocking ? 0 : 1
        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation {
                    duration: 320
                }
                NumberAnimation {
                    duration: 180
                }
            }
        }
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
        opacity: view.unlocking ? 0 : 0.35
        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation {
                    duration: 320
                }
                NumberAnimation {
                    duration: 180
                }
            }
        }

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

        width: view.unlocking ? 60 : input.text.length === 0 ? 50 : Math.min(360, dots.width + 32)
        height: view.unlocking ? 25.5 : 30
        radius: height / 2
        Behavior on height {
            NumberAnimation {
                duration: 180
            }
        }
        color: view.status === "wrong" ? "#5a1717" : "black"
        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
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
            visible: input.text.length === 0 && !view.unlocking
        }

        Text {
            anchors.centerIn: parent
            opacity: view.unlocking ? 1 : 0

            text: Qt.formatDateTime(clock.date, "h:mm AP").replace(/ AM| PM/, "")
            color: "white"
            font.pixelSize: 14
            font.weight: 600
            font.family: "SF Pro Display"

            Behavior on opacity {
                SequentialAnimation {
                    PauseAnimation {
                        duration: 350
                    }
                    NumberAnimation {
                        duration: 200
                    }
                }
            }
        }

        Row {
            id: dots

            anchors.centerIn: parent
            spacing: 5
            opacity: view.checking ? 0.4 : 1

            Repeater {
                model: 32

                Rectangle {
                    required property int index
                    readonly property bool shown: index < input.text.length

                    width: 7
                    height: 7
                    radius: 4
                    color: "#f2ead8"

                    visible: shown
                    scale: shown ? 1 : 0

                    Behavior on scale {
                        NumberAnimation {
                            duration: 160
                            easing.type: Easing.OutBack
                        }
                    }
                }
            }
        }
    }

    TextInput {
        id: input

        opacity: 0
        focus: true
        echoMode: TextInput.Password
        readOnly: view.checking || view.unlocking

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
