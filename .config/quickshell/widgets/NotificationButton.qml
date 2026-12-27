// widgets/NotificationButton.qml
// Click to open the notification panel, right click for do not disturb

import "../services" as Services
import "../theme"

BarItem {
    id: root

    readonly property int count: Services.Notifications.count
    readonly property bool dnd: Services.Notifications.dnd

    interactive: true
    text: dnd ? "\u{f009b}" : "\u{f009a}"
    textSize: Theme.bellIconSize
    tooltip: (count === 1 ? "1 notification" : count + " notifications") + (dnd ? "\nDo not disturb is on" : "")
    onClicked: Services.Notifications.togglePanel()
    onRightClicked: Services.Notifications.toggleDnd()

    // Count, on the top right corner of the bell
    Label {
        x: root.width - Theme.padding - 2
        y: 6
        visible: root.count > 0
        text: root.count > 99 ? "99+" : root.count
        font.pixelSize: Theme.badgeFontSize
        font.bold: false
    }
}
