// modules/Clock.qml

import "../widgets" as Widgets
import Quickshell

Widgets.BarItem {
    id: root

    property bool showDate: false

    interactive: true
    text: Qt.formatDateTime(clock.date, showDate ? "dddd, MMMM dd, yyyy (hh:mm)" : "hh:mm")
    onClicked: showDate = !showDate

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
