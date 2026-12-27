// services/Disk.qml

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: disk

    // One entry per filesystem
    property var free: [] // percent
    property var details: []

    Process {
        id: free_proc
        // Skips mount points that share a filesystem, like btrfs subvolumes
        command: ["sh", "-c", "df -h --output=source,pcent,avail,size,target / /home | awk 'NR > 1 && !seen[$1]++ { print 100 - $2, $5 \": \" $3 \" free of \" $4 }'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n").filter(line => line !== "");
                disk.free = lines.map(line => line.split(" ")[0]);
                disk.details = lines.map(line => line.slice(line.indexOf(" ") + 1));
            }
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
