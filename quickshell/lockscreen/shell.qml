import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    WlSessionLock {
        id: lock
        locked: true

        WlSessionLockSurface {
            LockView {
                anchors.fill: parent
                onUnlocked: {
                    lock.locked = false;
                    Qt.quit();
                }
            }
        }
    }

}
