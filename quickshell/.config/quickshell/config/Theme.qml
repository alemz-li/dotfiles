pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // Monochrome palette
    readonly property color bg: "#f00a0a0a"
    readonly property color bgSolid: "#0a0a0a"
    readonly property color surface: "#181818"
    readonly property color surfaceHover: "#242424"
    readonly property color surfaceActive: "#b3b3b3"
    readonly property color borderColor: "#2b2b2b"
    readonly property color fg: "#e6e6e6"
    readonly property color fgDim: "#9a9a9a"
    readonly property color fgMuted: "#5c5c5c"
    readonly property color accent: "#b3b3b3"
    readonly property color accentText: "#0a0a0a"

    // Shape
    readonly property int radius: 18
    readonly property int innerRadius: 12

    // Typography
    readonly property string font: "RobotoMono Nerd Font"
    readonly property string iconFont: "Symbols Nerd Font"
    readonly property int fontSize: 14
    readonly property int fontSizeSmall: 12
    readonly property int iconSize: 17

    // Motion
    readonly property int animDuration: 320
    readonly property int animDurationFast: 160
    readonly property int easing: Easing.OutCubic

    // Island geometry per state
    readonly property int minimalHeight: 42
    readonly property int hoverWidth: 640
    readonly property int hoverHeight: 100
    readonly property int osdWidth: 320
    readonly property int osdHeight: 46
    readonly property int controlWidth: 480
    readonly property int controlHeight: 900
    readonly property int powerWidth: 400
    readonly property int powerHeight: 130
    readonly property int launcherWidth: 540
    readonly property int launcherHeight: 560
    readonly property int notifWidth: 460
}
