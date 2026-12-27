// services/Memory.qml

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: memory
    property string used_percentage: ""

    Process {
        id: used_proc
        command: ["awk", "/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {printf \"%.1f\", (t-a)/t*100}", "/proc/meminfo"]
        stdout: StdioCollector {
            onStreamFinished: memory.used_percentage = this.text.trim()
        }
    }

    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: used_proc.running = true
    }
}
