// services/Screens.qml

pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
    // Where popups that don't belong to a bar should open
    readonly property var focused: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null
}
