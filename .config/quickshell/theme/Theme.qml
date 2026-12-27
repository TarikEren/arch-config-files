// theme/Theme.qml
// Every colour, font and size used by the shell. Values match the Waybar theme.

pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // Colours
    readonly property color bg: "#293136"
    readonly property color fg: "#D3C6AA"
    readonly property color muted: "#859289"
    readonly property color hover: "#4F585E"
    readonly property color border: "#475258"
    readonly property color critical: "#E67E80"
    readonly property color accent: "#1793D1"

    // Module backgrounds
    readonly property color cpu: "#3F5865"
    readonly property color memory: "#59464C"
    readonly property color disk: "#55544A"
    readonly property color battery: "#48584E"

    // Font. Icons come from the Nerd Font through font fallback
    readonly property string fontFamily: "Adwaita Sans"
    readonly property int fontSize: 12
    readonly property int menuFontSize: 14
    readonly property int menuIconSize: 18
    readonly property int bellIconSize: 15
    readonly property int badgeFontSize: 9

    // Sizes
    readonly property int barHeight: 39
    readonly property int itemHeight: 31
    readonly property int padding: 6
    readonly property int spacing: 6
    readonly property int margin: 10
    readonly property int menuWidth: 300
    readonly property int menuRowHeight: 36
    readonly property int launcherWidth: 480
}
