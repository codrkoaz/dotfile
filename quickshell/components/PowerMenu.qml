
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../settings"

Item {
    id: powerMenu

    signal closeRequested()

    implicitWidth: 360
    implicitHeight: 135

    property int holdDuration: 1200
    property string selectedAction: ""
    property string statusText: "Hold an icon to confirm"
    property real progress: 0

    property color accentColor: Colors.accent
    property color foregroundColor: Colors.foreground
    property color mutedColor: Colors.muted
    property color surfaceColor: Colors.surface

    Process {
        id: powerActionProcess

        command: ["sh", "-c", ""]

        onExited: (exitCode, exitStatus) => {
            console.log("Power action process exited:", exitCode, exitStatus)

            if (exitCode !== 0) {
                powerMenu.statusText = "Action failed - check terminal"
                console.warn("Power action failed:", exitCode)
            }
        }
    }

    function executeAction(action) {
        let command = ""

        switch (action) {
        case "Sleep":
            command = "systemctl suspend"
            break

        case "Log out":
            command = "hyprctl dispatch exit"
            break

        case "Lock":
            command = "if command -v hyprlock >/dev/null 2>&1; then exec hyprlock; elif command -v swaylock >/dev/null 2>&1; then exec swaylock; elif command -v gtklock >/dev/null 2>&1; then exec gtklock; else loginctl lock-session; fi"
            break

        case "Reboot":
            command = "systemctl reboot"
            break

        case "Shut down":
            command = "systemctl poweroff"
            break

        default:
            console.warn("Unknown power action:", action)
            return
        }

        console.log("POWER ACTION ACTIVATED:", action)

        powerActionProcess.command = ["sh", "-c", command]
        powerActionProcess.running = true
    }

    function beginHold(action) {
        if (holdTimer.running)
            return

        selectedAction = action
        progress = 0
        statusText = "Keep holding to " + action.toLowerCase()

        holdTimer.elapsed = 0
        holdTimer.start()
    }

    function cancelHold() {
        holdTimer.stop()
        holdTimer.elapsed = 0

        selectedAction = ""
        progress = 0
        statusText = "Hold an icon to confirm"
    }

    function completeHold() {
        const action = selectedAction

        holdTimer.stop()
        holdTimer.elapsed = 0

        progress = 1
        statusText = "Executing " + action.toLowerCase()

        console.log("POWER ACTION ACTIVATED:", action)

        selectedAction = ""
        progress = 0

        executeAction(action)
    }

    Timer {
        id: holdTimer

        interval: 16
        repeat: true

        property int elapsed: 0

        onTriggered: {
            elapsed += interval

            powerMenu.progress = Math.min(
                1,
                elapsed / powerMenu.holdDuration
            )

            if (elapsed >= powerMenu.holdDuration) {
                powerMenu.completeHold()
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 8

        Row {
            width: 340
            height: 72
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

                    width: 68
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
                                        c,
                                        c,
                                        r,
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
                        font.pixelSize: 9
                    }
                }
            }
        }

        Text {
            width: 340

            horizontalAlignment: Text.AlignHCenter

            text: powerMenu.statusText

            color: powerMenu.selectedAction === ""
                   ? powerMenu.mutedColor
                   : powerMenu.accentColor

            font.pixelSize: 11
        }
    }
}
