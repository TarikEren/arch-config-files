// shell.qml

import "modules"
import Quickshell

ShellRoot {
    id: root

    // One bar per monitor. Also recreates the bar when a monitor reconnects
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    SuperMenu {}
    Launcher {}
    OSD {}
}
