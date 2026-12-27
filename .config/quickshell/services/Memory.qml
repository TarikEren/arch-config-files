// services/Memory.qml

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: memory
    property string used_percentage: ""
    property string used_gib: ""
    property string total_gib: ""

    Process {
        id: used_proc
        command: ["awk", "/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {printf \"%.1f %.1f %.1f\", (t-a)/t*100, (t-a)/1048576, t/1048576}", "/proc/meminfo"]
        stdout: StdioCollector {
            onStreamFinished: [memory.used_percentage, memory.used_gib, memory.total_gib] = this.text.trim().split(" ")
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
