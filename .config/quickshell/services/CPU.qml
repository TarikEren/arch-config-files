// services/CPU.qml

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: cpu

    property real usage: 0 // percent

    property real lastTotal: 0
    property real lastIdle: 0

    // The counters only grow, so usage is what changed since the last read
    function update(stat) {
        // user nice system idle iowait irq softirq steal
        const times = stat.split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
        const total = times.reduce((sum, time) => sum + time, 0);
        const idle = times[3] + times[4];

        if (total > lastTotal)
            usage = 100 * (1 - (idle - lastIdle) / (total - lastTotal));
        lastTotal = total;
        lastIdle = idle;
    }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: cpu.update(text())
    }

    Timer {
        interval: 5000
        repeat: true
        running: true
        onTriggered: stat.reload()
    }
}
