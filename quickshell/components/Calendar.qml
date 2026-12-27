
import QtQuick
import Quickshell
import QtQuick.Effects
import "../settings"

Item {
    id: calendarArea

    SystemClock {
        id: calendarClock
        precision: SystemClock.Minutes
    }

    anchors.top: parent.top
    anchors.topMargin: 44
    anchors.horizontalCenter: parent.horizontalCenter

    width: 190
    height: 122

    Row {
        anchors.fill: parent
        spacing: 10

        Repeater {
            model: 5

            delegate: Item {
                required property int index

                width: 30
                height: 113

                property var dayDate: {
                    const now = calendarClock.date;
                    return new Date(
                        now.getFullYear(),
                        now.getMonth(),
                        now.getDate() + index - 2
                    );
                }

                property bool isToday: index === 2

                property real dayOpacity: {
                    if (index === 2)
                        return 1.;

                    if (index === 1 || index === 3)
                        return 0.2;

                    return 0.25;
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 10

                    opacity: dayOpacity

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 250
                        }
                    }

                    layer.enabled: index !== 2

                    layer.effect: MultiEffect {
                        blurEnabled: true
                        blur: 0.8
                        blurMax: 9
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter

                        text: Qt.formatDateTime(dayDate, "ddd").toUpperCase()
                        color: Colors.foreground

                        font {
                            family: "SF Pro Display"
                            pixelSize: 9
                            bold: isToday
                        }
                    }

                    Rectangle {
                        width: 30
                        height: 2

                        anchors.horizontalCenter: parent.horizontalCenter

                        radius: 15
                        color: "transparent"

                        Text {
                            anchors.centerIn: parent

                            text: Qt.formatDateTime(dayDate, "d")

                            color: isToday
                                ? Colors.accent
                                : Colors.muted

                            font {
                                family: "SF Pro Display"
                                pixelSize: 16
                                bold: true
                            }
                        }
                    }
                }
            }
        }
    }
}
