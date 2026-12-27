// widgets/CPUWidget.qml

import "../services" as Services
import "../theme"

BarItem {
    color: Theme.cpu
    text: Math.round(Services.CPU.usage) + "% \u{f2db}"
}
