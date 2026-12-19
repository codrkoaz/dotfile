pragma Singleton

import QtQuick

QtObject {
    property color background: "#2E3440"
    property color surface: "#3B4252"
    property color accent: "#D8DEE9"
    property color foreground: "#ECEFF4"
    property color muted: "#4C566A"

    function applyTheme(theme) {
        background = theme.background;
        surface = theme.surface;
        accent = theme.accent;
        foreground = theme.foreground;
        muted = theme.muted;
    }
}
