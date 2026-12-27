// modules/Clock.qml
// Hover for the calendar and scroll to change its month, click to show the date

import "../widgets" as Widgets
import Quickshell

Widgets.BarItem {
    id: root

    property bool showDate: false

    interactive: true
    text: Qt.formatDateTime(clock.date, showDate ? "dddd, MMMM dd, yyyy (hh:mm)" : "hh:mm")
    onClicked: showDate = !showDate
    onScrolled: steps => calendar.monthOffset -= steps
    onHoveredChanged: if (hovered)
        calendar.monthOffset = 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Widgets.Tooltip {
        target: root
        shown: root.hovered

        Widgets.Calendar {
            id: calendar
            today: clock.date
        }
    }
}
