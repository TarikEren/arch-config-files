// widgets/MenuButton.qml

import "../theme"
import "../services" as Services

BarItem {
    interactive: true
    text: "\u{f08c7}"
    textColor: Theme.accent
    textSize: Theme.menuIconSize
    tooltip: "Super menu"
    onClicked: Services.Menu.toggle()
}
