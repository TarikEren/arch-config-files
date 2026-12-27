// widgets/NotificationButton.qml
// Click to open the notification panel, right click for do not disturb

import "../services" as Services

BarItem {
    readonly property int count: Services.Notifications.count
    readonly property bool dnd: Services.Notifications.dnd

    interactive: true
    text: (dnd ? "\u{f009b}" : (count > 0 ? "\u{f116b}" : "\u{f009a}")) + (count > 0 ? " " + count : "")
    textSize: 14
    tooltip: (count === 1 ? "1 notification" : count + " notifications") + (dnd ? "\nDo not disturb is on" : "")
    onClicked: Services.Notifications.togglePanel()
    onRightClicked: Services.Notifications.toggleDnd()
}
