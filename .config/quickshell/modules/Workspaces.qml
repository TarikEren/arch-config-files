// modules/Workspaces.qml

pragma ComponentBehavior: Bound

import "../theme"
import "../widgets" as Widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

RowLayout {
    id: root
    spacing: Theme.spacing

    // Always 1-5, plus any other workspace that exists. Special workspaces have negative ids
    readonly property var workspaceIds: {
        const extra = Hyprland.workspaces.values.map(w => w.id).filter(id => id > 5);
        return [1, 2, 3, 4, 5].concat(extra.sort((a, b) => a - b));
    }

    Repeater {
        // ScriptModel diffs the array, so delegates aren't rebuilt on every focus change
        model: ScriptModel {
            values: root.workspaceIds
        }

        delegate: Rectangle {
            id: ws

            required property int modelData

            readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === ws.modelData)
            readonly property bool isActive: !!Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === ws.modelData
            readonly property bool isUrgent: !!workspace && workspace.urgent
            readonly property bool hasWindows: !!workspace && workspace.toplevels.values.length > 0

            implicitWidth: label.implicitWidth + Theme.padding * 2
            implicitHeight: 27
            color: isActive ? Theme.fg : (isUrgent ? Theme.critical : "transparent")

            Behavior on color {
                ColorAnimation {
                    duration: 200
                }
            }

            Widgets.Label {
                id: label
                anchors.centerIn: parent
                text: ws.modelData
                color: ws.isActive || ws.isUrgent ? Theme.bg : Theme.fg
                opacity: ws.isActive || ws.isUrgent || ws.hasWindows ? 1 : 0.5
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                // Lua syntax, like every dispatch since Hyprland's config moved to Lua
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${ws.modelData} })`)
            }
        }
    }
}
