// widgets/Calendar.qml
// One month, with ISO week numbers. Weeks start on Monday.

pragma ComponentBehavior: Bound

import "../theme"
import QtQuick

Column {
    id: root

    required property date today
    property int monthOffset: 0 // 0 is the current month

    readonly property date month: new Date(today.getFullYear(), today.getMonth() + monthOffset, 1)
    readonly property int leadingDays: (month.getDay() + 6) % 7
    readonly property int cellSize: 26

    function dayAt(index: int): date {
        return new Date(month.getFullYear(), month.getMonth(), 1 - leadingDays + index);
    }

    // The ISO week belongs to the year that contains its Thursday
    function weekNumber(monday: date): int {
        const thursday = new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + 3);
        const firstDay = new Date(thursday.getFullYear(), 0, 1);
        return 1 + Math.floor(Math.round((thursday - firstDay) / 86400000) / 7);
    }

    spacing: Theme.spacing

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDate(root.month, "MMMM yyyy")
        font.pixelSize: Theme.fontSize + 2
    }

    // 8 columns: the week number, then Monday to Sunday
    Grid {
        columns: 8

        Repeater {
            model: ["", "Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

            Label {
                required property string modelData

                width: root.cellSize
                height: root.cellSize
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: modelData
                color: Theme.accent
            }
        }

        Repeater {
            model: 6 * 8

            Rectangle {
                id: cell

                required property int index

                readonly property bool isWeek: index % 8 === 0
                readonly property date day: root.dayAt(Math.floor(index / 8) * 7 + Math.max(0, index % 8 - 1))
                readonly property bool isToday: !isWeek && day.toDateString() === root.today.toDateString()

                width: root.cellSize
                height: root.cellSize
                color: isToday ? Theme.fg : "transparent"

                Label {
                    anchors.centerIn: parent
                    text: cell.isWeek ? root.weekNumber(cell.day) : cell.day.getDate()
                    color: cell.isToday ? Theme.bg : (cell.isWeek ? Theme.muted : Theme.fg)
                    font.bold: !cell.isWeek
                    opacity: cell.isWeek || cell.day.getMonth() === root.month.getMonth() ? 1 : 0.35
                }
            }
        }
    }
}
