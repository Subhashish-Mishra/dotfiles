pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string font: "FiraCode Nerd Font Mono"
    readonly property color base: "#1e1e2e"
    readonly property color pill: Qt.rgba(0.118, 0.118, 0.180, 0.80)
    readonly property color surface0: "#313244"
    readonly property color surface1: "#45475a"
    readonly property color overlay0: "#6c7086"
    readonly property color dim: "#585b70"
    readonly property color text: "#cdd6f4"
    readonly property color subtext: "#a6adc8"
    readonly property color crust: "#11111b"
    readonly property color red: "#f38ba8"
    readonly property color peach: "#fab387"
    readonly property color sky: "#89dceb"
    readonly property color green: "#a6e3a1"
    readonly property color yellow: "#f9e2af"
    readonly property color pink: "#f5c2e7"

    // one modifier per monitor
    readonly property var monitors: ({
        "DP-1":     { label: "󰖳  Super", accent: "#d0a8ff", first: 1,  full: true  },
        "DP-2":     { label: "󰘵  Alt R", accent: "#62b6ff", first: 11, full: false },
        "HDMI-A-1": { label: "󰘵  Alt L", accent: "#4dffa0", first: 21, full: false }
    })
    readonly property var fallback: ({ label: "", accent: "#d0a8ff", first: 1, full: false })
}
