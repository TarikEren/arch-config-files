// services/Brightness.qml
// Does nothing on machines without a backlight

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: brightness

    property string device: ""
    property int maximum: 0
    property real level: -1 // 0 to 1, -1 until it's known

    signal changed

    function update(value: int): void {
        // The same curve as "brightnessctl -e4" in the keybinds, so a key press is 5%
        const next = Math.pow(value / maximum, 1 / 4);
        if (next === level)
            return;
        const known = level >= 0;
        level = next;
        if (known)
            changed();
    }

    Process {
        running: true
        command: ["sh", "-c", "for d in /sys/class/backlight/*; do [ -r $d/max_brightness ] && echo $d $(cat $d/max_brightness) && break; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [device, maximum] = this.text.trim().split(" ");
                if (!device)
                    return;
                brightness.maximum = Number(maximum);
                brightness.device = device;
            }
        }
    }

    FileView {
        path: brightness.device ? brightness.device + "/brightness" : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: brightness.update(Number(text()))
    }
}
