// services/Notifications.qml
// Follows swaync, which still shows and stores the notifications

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: notifications

    property int count: 0
    property bool dnd: false

    function togglePanel(): void {
        Quickshell.execDetached(["swaync-client", "-t", "-sw"]);
    }

    function toggleDnd(): void {
        Quickshell.execDetached(["swaync-client", "-d", "-sw"]);
    }

    // Prints a line of JSON on every change
    Process {
        id: subscription
        running: true
        command: ["swaync-client", "-swb"]
        stdout: SplitParser {
            onRead: line => {
                if (line.trim() === "")
                    return;
                const status = JSON.parse(line);
                notifications.count = Number(status.text);
                notifications.dnd = status.alt.startsWith("dnd");
            }
        }
        onExited: restart.start()
    }

    Timer {
        id: restart
        interval: 5000
        onTriggered: subscription.running = true
    }
}
