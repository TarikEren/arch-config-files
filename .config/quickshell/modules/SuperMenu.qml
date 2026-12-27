// modules/SuperMenu.qml
// Arrows or J/K to move, Enter to choose, Backspace to go back, Escape to close

pragma ComponentBehavior: Bound

import "../services" as Services
import "../theme"
import "../widgets" as Widgets
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Wayland

PanelWindow {
    id: root

    readonly property bool hasWifi: Networking.devices.values.some(d => d.type === DeviceType.Wifi)
    readonly property bool hasBluetooth: Bluetooth.defaultAdapter !== null

    // An item opens a page or runs a command. A note says why it can't be used
    readonly property var pages: ({
            main: [
                { icon: "\u{f0425}", text: "Power", page: "power" },
                { icon: "\u{f21e}", text: "Health", page: "health" },
                { icon: "\u{f05a9}", text: "Wi-Fi", command: ["kitty", "sudo", "impala"], note: hasWifi ? "" : "No device" },
                { icon: "\u{f00af}", text: "Bluetooth", command: ["kitty", "bluetui"], note: hasBluetooth ? "" : "Not available" }
            ],
            // Lock is first, so that a double click on Power can't shut down
            power: [
                { icon: "\u{f033e}", text: "Lock", command: ["hyprlock"] },
                { icon: "\u{f0904}", text: "Sleep", command: ["systemctl", "suspend"] },
                { icon: "\u{f0453}", text: "Reboot", command: ["reboot"] },
                { icon: "\u{f0425}", text: "Shutdown", command: ["shutdown", "now"] },
                { icon: "\u{f060}", text: "Back", page: "main" }
            ],
            health: [
                { icon: "\u{f06b0}", text: "System Update", command: inTerminal("sudo pacman -Syu") },
                { icon: "\u{f0128}", text: "Resource Monitor", command: ["kitty", "btop"] },
                { icon: "\u{f02d}", text: "Current Boot Errors", command: inTerminal("journalctl -p 3 -b") },
                { icon: "\u{f071}", text: "Failed Services", command: inTerminal("systemctl --failed") },
                { icon: "\u{f060}", text: "Back", page: "main" }
            ]
        })
    readonly property var items: pages[Services.Menu.page] ?? pages.main
    property int selected: 0

    // Keeps the terminal open once the command is done
    function inTerminal(command: string): var {
        return ["kitty", "bash", "-c", `${command}; echo; read -n 1 -s -r -p "Press any key to close"`];
    }

    function move(step: int): void {
        selected = (selected + step + items.length) % items.length;
    }

    function choose(item: var): void {
        if (item.note)
            return;
        if (item.page) {
            Services.Menu.open(item.page);
        } else {
            Services.Menu.close();
            Quickshell.execDetached(item.command);
        }
    }

    onItemsChanged: selected = 0
    onVisibleChanged: selected = 0

    visible: Services.Menu.opened
    screen: Services.Screens.focused
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-menu"

    // Covers the screen, so that a click outside of the menu closes it
    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Services.Menu.close()
    }

    Rectangle {
        anchors.centerIn: parent
        width: Theme.menuWidth
        height: column.height + Theme.margin * 2
        color: Theme.bg
        border.color: Theme.border
        focus: true

        Keys.onPressed: event => {
            event.accepted = true;
            switch (event.key) {
            case Qt.Key_Escape:
                Services.Menu.close();
                break;
            case Qt.Key_Backspace:
                Services.Menu.open("main");
                break;
            case Qt.Key_Down:
            case Qt.Key_Tab:
            case Qt.Key_J:
                root.move(1);
                break;
            case Qt.Key_Up:
            case Qt.Key_Backtab:
            case Qt.Key_K:
                root.move(-1);
                break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
                // Holding Enter must not run through the pages
                if (!event.isAutoRepeat)
                    root.choose(root.items[root.selected]);
                break;
            }
        }

        // Clicks on the border shouldn't close the menu
        MouseArea {
            anchors.fill: parent
        }

        Column {
            id: column

            x: Theme.margin
            y: Theme.margin
            width: parent.width - Theme.margin * 2

            Repeater {
                model: root.items

                Rectangle {
                    id: row

                    required property int index
                    required property var modelData

                    readonly property bool isSelected: index === root.selected

                    width: column.width
                    height: Theme.menuRowHeight
                    color: isSelected ? Theme.fg : "transparent"

                    Widgets.Label {
                        id: icon
                        x: Theme.margin
                        width: 24
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.icon
                        color: row.isSelected ? Theme.bg : Theme.fg
                        opacity: name.opacity
                        font.pixelSize: Theme.menuFontSize
                    }

                    Widgets.Label {
                        id: name
                        anchors.left: icon.right
                        anchors.leftMargin: Theme.spacing
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.text
                        color: row.isSelected ? Theme.bg : Theme.fg
                        opacity: row.modelData.note ? 0.5 : 1
                        font.pixelSize: Theme.menuFontSize
                    }

                    Widgets.Label {
                        anchors.right: parent.right
                        anchors.rightMargin: Theme.margin
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.note ?? ""
                        color: row.isSelected ? Theme.bg : Theme.muted
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        // Not onEntered: a menu opening under the mouse would lose its selection
                        onPositionChanged: root.selected = row.index
                        onClicked: root.choose(row.modelData)
                    }
                }
            }
        }
    }
}
