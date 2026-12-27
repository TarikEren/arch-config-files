// widgets/MemoryWidget.qml

import "../services" as Services
import "../theme"

BarItem {
    color: Theme.memory
    text: Math.round(Services.Memory.used_percentage) + "% \u{f0c9}"
}
