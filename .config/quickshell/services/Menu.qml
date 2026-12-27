// services/Menu.qml
// State of the super menu. The menu itself is modules/SuperMenu.qml

pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: menu

    property bool opened: false
    property string page: "main"

    function open(name: string): void {
        Launcher.close();
        Themes.refresh();
        page = name;
        opened = true;
    }

    function close(): void {
        opened = false;
    }

    function toggle(): void {
        if (opened)
            close();
        else
            open("main");
    }

    // qs ipc call menu toggle
    // qs ipc call menu open power
    IpcHandler {
        target: "menu"

        function toggle(): void {
            menu.toggle();
        }

        function open(page: string): void {
            menu.open(page);
        }
    }
}
