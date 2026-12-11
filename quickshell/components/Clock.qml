
import QtQuick
import QtQuick.Controls

Text {
anchors.centerIn: parent
    id: clockDisplay
    color: "white"
    font.pixelSize: 14

    function updateClock() {
        var now = new Date()

        var h = now.getHours() % 12
        if (h === 0) h = 12

        var m = now.getMinutes()

        clockDisplay.text =
            (h < 10 ? "0" : "") + h + ":" +
            (m < 10 ? "0" : "") + m 
    }

    Component.onCompleted: updateClock()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: clockDisplay.updateClock()
    }
}
