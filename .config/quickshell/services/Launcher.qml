// services/Launcher.qml
// State, search and app starting for modules/Launcher.qml

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: launcher

    property bool opened: false

    function open(): void {
        Menu.close();
        opened = true;
    }

    function close(): void {
        opened = false;
    }

    function toggle(): void {
        if (opened)
            close();
        else
            open();
    }

    // Lower case without accents, so "i" also finds "ı" and "İ"
    function fold(text: string): string {
        return text.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/ı/g, "i");
    }

    // 0 when the app doesn't match
    function score(app: var, query: string): int {
        const name = fold(app.name);
        if (name.startsWith(query))
            return 4;
        if (name.split(/[\s\-_.]+/).some(word => word.startsWith(query)))
            return 3;
        if (name.includes(query))
            return 2;
        return fold([app.genericName, app.id, ...app.keywords].join(" ")).includes(query) ? 1 : 0;
    }

    // Best match first, then the most used, then by name
    function search(text: string): var {
        const query = fold(text.trim());
        const counts = usage.counts;
        return DesktopEntries.applications.values.map(app => ({
                    app,
                    score: score(app, query),
                    count: counts[app.id] ?? 0
                })).filter(result => result.score > 0).sort((a, b) => b.score - a.score || b.count - a.count || a.app.name.localeCompare(b.app.name)).map(result => result.app);
    }

    function start(app: var): void {
        close();
        usage.counts = Object.assign({}, usage.counts, {
            [app.id]: (usage.counts[app.id] ?? 0) + 1
        });
        file.writeAdapter();
        Quickshell.execDetached({
            command: app.runInTerminal ? ["kitty", ...app.command] : app.command,
            workingDirectory: app.workingDirectory || Quickshell.env("HOME")
        });
    }

    // How often each app was started. Kept in ~/.local/state, outside of the dotfiles
    FileView {
        id: file
        path: Quickshell.statePath("launcher.json")
        printErrors: false // Doesn't exist until the first app is started

        JsonAdapter {
            id: usage
            property var counts: ({})
        }
    }

    // qs ipc call launcher toggle
    IpcHandler {
        target: "launcher"

        function toggle(): void {
            launcher.toggle();
        }
    }
}
