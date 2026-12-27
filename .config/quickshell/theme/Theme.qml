// theme/Theme.qml
// Every colour, font and size used by the shell

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: theme

    // Applied with tinty, see ~/.config/themes
    readonly property string scheme: palette.scheme

    // Colours
    readonly property color bg: palette.base00
    readonly property color fg: palette.base05
    readonly property color muted: palette.base03
    readonly property color hover: palette.base02
    readonly property color border: palette.base02
    readonly property color critical: palette.base08
    readonly property color accent: palette.base0D

    // Module backgrounds, tinted with a colour of the theme
    readonly property color cpu: tinted(palette.base0D)
    readonly property color memory: tinted(palette.base08)
    readonly property color disk: tinted(palette.base0A)
    readonly property color battery: tinted(palette.base0B)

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

    function tinted(tint: color): color {
        const mix = (a, b) => a + (b - a) * 0.25;
        return Qt.rgba(mix(bg.r, tint.r), mix(bg.g, tint.g), mix(bg.b, tint.b), 1);
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/themes/quickshell.json"
        watchChanges: true
        printErrors: false // Doesn't exist until the first "tinty apply"
        onFileChanged: reload()
        onLoadFailed: retry.start()

        // The defaults are my-everforest
        JsonAdapter {
            id: palette
            property string scheme: ""
            property string base00: "#293136"
            property string base02: "#4d5960"
            property string base03: "#859289"
            property string base05: "#d3c6aa"
            property string base08: "#e67e80"
            property string base0A: "#dbbc7f"
            property string base0B: "#a7c080"
            property string base0D: "#7fbbb3"
        }
    }

    // A missing directory can't be watched
    Timer {
        id: retry
        interval: 5000
        onTriggered: file.reload()
    }
}
