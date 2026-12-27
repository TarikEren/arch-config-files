// modules/Hardware.qml

import "../theme"
import "../widgets" as Widgets
import QtQuick.Layouts

RowLayout {
    spacing: Theme.spacing

    Widgets.BatteryWidget {}
    Widgets.CPUWidget {}
    Widgets.MemoryWidget {}
    Widgets.DiskWidget {}
}
