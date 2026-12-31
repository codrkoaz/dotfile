import Quickshell
import QtQuick

// Safe preview: an ordinary window, it does NOT lock your computer
FloatingWindow {
    implicitWidth: 1280
    implicitHeight: 720

    LockView {
        anchors.fill: parent
        onUnlocked: Qt.quit()
    }
}
