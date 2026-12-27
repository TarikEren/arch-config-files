// widgets/MenuButton.qml

import "../theme"
import Quickshell

BarItem {
    interactive: true
    text: "\u{f08c7}"
    textColor: Theme.accent
    textSize: Theme.menuIconSize
    tooltip: "Super menu"
    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/waybar/scripts/super_menu.sh"])
}
