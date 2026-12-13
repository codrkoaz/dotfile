import Quickshell
import Quickshell.Io
import QtQuick

Item {
    id: ipc

    signal openWallpapers
    signal openThemes

    IpcHandler {
        target: "island"

        function openWallpapers() {
            ipc.openWallpapers();
        }

        function openThemes() {
            ipc.openThemes();
        }
    }
}
