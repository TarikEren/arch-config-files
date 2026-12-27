// services/Disk.qml

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: disk

    property var free: [] // percent, one entry per filesystem

    Process {
        id: free_proc
        // Skips mount points that share a filesystem, like btrfs subvolumes
        command: ["sh", "-c", "df --output=source,pcent / /home | awk 'NR > 1 && !seen[$1]++ { print 100 - $2 }'"]
        stdout: StdioCollector {
            onStreamFinished: disk.free = this.text.trim().split("\n").filter(line => line !== "")
        }
    }

    Timer {
        interval: 30000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: free_proc.running = true
    }
}
