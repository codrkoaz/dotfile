
import QtQuick
import QtQuick.Effects
import Quickshell
import "../settings"

Item {
    id: powerMenu

    signal closeRequested()

    implicitWidth: 430
    implicitHeight: 120

    property int holdDuration: 1200
    property string selectedAction: ""
    property string statusText: "Hold an icon to confirm"
    property real progress: 0

    property color accentColor: Colors.accent
    property color foregroundColor: Colors.foreground
    property color mutedColor: Colors.muted
    property color surfaceColor: Colors.surface

    function executeAction(action) {
        switch (action) {
        case "Sleep":
            Quickshell.execDetached("systemctl suspend")
            break
        case "Log out":
            Quickshell.execDetached("hyprctl dispatch exit")
            break
        case "Lock":
            Quickshell.execDetached("loginctl lock-session")
            break
        case "Reboot":
            Quickshell.execDetached("systemctl reboot")
            break
        case "Shut down":
            Quickshell.execDetached("systemctl poweroff")
            break
        }
    }

    function beginHold(action) {
        selectedAction = action
        statusText = "Keep holding to " + action.toLowerCase()
        holdTimer.restart()
    }

    function cancelHold() {
        holdTimer.stop()
        selectedAction = ""
        statusText = "Hold an icon to confirm"
        progress = 0
    }

    Timer {
        id: holdTimer
        interval: 16
        repeat: true
        property int elapsed: 0

        onTriggered: {
            elapsed += interval
            powerMenu.progress = Math.min(
                1, elapsed / powerMenu.holdDuration
            )

            if (elapsed >= powerMenu.holdDuration) {
                stop()

                const action = powerMenu.selectedAction

                powerMenu.progress = 0
                powerMenu.selectedAction = ""
                powerMenu.statusText = "Hold an icon to confirm"

                powerMenu.executeAction(action)
            }
        }

        onRunningChanged: {
            if (running)
                elapsed = 0
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 8

        Row {
            width: 410
            height: 72
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 0

            Repeater {
                model: [
                    {
                        name: "Sleep",
                        icon: "../assets/icons/power-sleep-symbolic.svg"
                    },
                    {
                        name: "Log out",
                        icon: "../assets/icons/power-logout-symbolic.svg"
                    },
                    {
                        name: "Lock",
                        icon: "../assets/icons/power-lock-symbolic.svg"
                    },
                    {
                        name: "Reboot",
                        icon: "../assets/icons/power-reboot-symbolic.svg"
                    },
                    {
                        name: "Shut down",
                        icon: "../assets/icons/power-shutdown-symbolic.svg"
                    }
                ]

                delegate: Item {
                    required property var modelData

                    width: 82
                    height: 72

                    Item {
                        id: iconCircle

                        width: 44
                        height: 44

                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top

                        Canvas {
                            id: progressRing
                            anchors.fill: parent

                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)

                                const c = width / 2
                                const r = 20

                                ctx.lineWidth = 2
                                ctx.strokeStyle =
                                    powerMenu.mutedColor.toString()

                                ctx.beginPath()
                                ctx.arc(c, c, r, 0, Math.PI * 2)
                                ctx.stroke()

                                if (powerMenu.selectedAction === modelData.name) {
                                    ctx.strokeStyle =
                                        powerMenu.accentColor.toString()

                                    ctx.lineWidth = 2.5
                                    ctx.lineCap = "round"

                                    ctx.beginPath()
                                    ctx.arc(
                                        c, c, r,
                                        -Math.PI / 2,
                                        -Math.PI / 2 +
                                        Math.PI * 2 * powerMenu.progress
                                    )
                                    ctx.stroke()
                                }
                            }

                            Connections {
                                target: powerMenu

                                function onProgressChanged() {
                                    progressRing.requestPaint()
                                }

                                function onSelectedActionChanged() {
                                    progressRing.requestPaint()
                                }

                                function onAccentColorChanged() {
                                    progressRing.requestPaint()
                                }
                            }
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: 36
                            height: 36
                            radius: 18
                            color: powerMenu.surfaceColor

                            Image {
                                id: iconImage

                                anchors.centerIn: parent
                                width: 20
                                height: 20

                                source: modelData.icon
                                sourceSize: Qt.size(48, 48)
                                fillMode: Image.PreserveAspectFit
                                visible: false
                            }

                            MultiEffect {
                                anchors.centerIn: parent
                                width: 20
                                height: 20

                                source: iconImage
                                colorization: 1
                                colorizationColor: powerMenu.foregroundColor
                            }
                        }

                        MouseArea {
                            anchors.fill: parent

                            onPressed: {
                                powerMenu.beginHold(modelData.name)
                            }

                            onReleased: {
                                if (holdTimer.running)
                                    powerMenu.cancelHold()
                            }

                            onCanceled: {
                                powerMenu.cancelHold()
                            }
                        }
                    }

                    Text {
                        anchors.top: iconCircle.bottom
                        anchors.topMargin: 5
                        anchors.horizontalCenter: parent.horizontalCenter

                        text: modelData.name
                        color: powerMenu.foregroundColor
                        font.pixelSize: 10
                    }
                }
            }
        }

        Text {
            width: 410
            horizontalAlignment: Text.AlignHCenter

            text: powerMenu.statusText

            color: powerMenu.selectedAction === ""
                   ? powerMenu.mutedColor
                   : powerMenu.accentColor

            font.pixelSize: 11
        }
    }
}
