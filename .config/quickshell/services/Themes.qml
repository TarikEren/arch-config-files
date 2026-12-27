// services/Themes.qml
// The themes in ~/.config/themes/base16. New files show up when the menu opens

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: themes

    property var list: [] // { id, name }
    property bool available: false // Whether tinty is installed

    function refresh(): void {
        list_proc.running = true;
    }

    Process {
        id: list_proc
        running: true
        command: ["sh", "-c", `command -v tinty > /dev/null && echo yes || echo no
for file in ~/.config/themes/base16/*.yaml; do
    [ -r "$file" ] || continue
    echo "base16-$(basename "$file" .yaml)|$(sed -n 's/^name: *"\\(.*\\)".*/\\1/p' "$file")"
done`]
        stdout: StdioCollector {
            onStreamFinished: {
                const [available, ...files] = this.text.trim().split("\n");
                themes.available = available === "yes";
                themes.list = files.map(line => line.split("|")).map(([id, name]) => ({
                            id,
                            name: name || id
                        }));
            }
        }
    }
}
