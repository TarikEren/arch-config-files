// widgets/DiskWidget.qml
// Free space, once per filesystem

import "../services" as Services
import "../theme"

BarItem {
    visible: Services.Disk.free.length > 0
    color: Theme.disk
    text: Services.Disk.free.map(percent => percent + "%").join(" ") + " \u{f0c7}"
    tooltip: Services.Disk.details.join("\n")
}
