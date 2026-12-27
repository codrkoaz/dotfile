
import Quickshell
import Quickshell.Io
import QtQuick

Item {
    id: ipc

    signal openWallpapers
    signal openThemes
    signal openLauncher
    signal showVolume
    signal showMute
    signal showBrightness

    IpcHandler {
        target: "island"

        function openWallpapers(): void {
            ipc.openWallpapers();
        }

        function openThemes(): void {
            ipc.openThemes();
        }

        function openLauncher(): void {
            ipc.openLauncher();
        }

        function showVolume(): void {
            ipc.showVolume();
        }

        function showMute(): void {
            ipc.showMute();
        }

        function showBrightness(): void {
            ipc.showBrightness();
        }
    }
}
