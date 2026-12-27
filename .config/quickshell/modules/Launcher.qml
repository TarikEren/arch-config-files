// modules/Launcher.qml
// Type to search, arrows, Tab or Ctrl+J/K to move, Enter to start, Escape to close

pragma ComponentBehavior: Bound

import "../services" as Services
import "../theme"
import "../widgets" as Widgets
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

Widgets.CenteredPopup {
    id: root

    readonly property int visibleRows: 8
    readonly property var results: visible ? Services.Launcher.search(input.text) : []

    function move(step: int): void {
        if (list.count > 0)
            list.currentIndex = (list.currentIndex + step + list.count) % list.count;
    }

    onVisibleChanged: input.clear()
    onResultsChanged: list.currentIndex = 0

    visible: Services.Launcher.opened
    panelWidth: Theme.launcherWidth
    panelHeight: search.height + Theme.margin * 3 + Theme.menuRowHeight * visibleRows
    WlrLayershell.namespace: "quickshell-launcher"
    onDismissed: Services.Launcher.close()

    Rectangle {
        id: search

        width: parent.width
        height: Theme.menuRowHeight
        color: "transparent"
        border.color: Theme.border

        TextInput {
            id: input

            anchors.fill: parent
            anchors.leftMargin: Theme.margin
            anchors.rightMargin: Theme.margin
            verticalAlignment: TextInput.AlignVCenter
            focus: true
            clip: true
            color: Theme.fg
            selectionColor: Theme.hover
            selectedTextColor: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: Theme.menuFontSize

            Keys.onPressed: event => {
                const ctrl = event.modifiers & Qt.ControlModifier;
                event.accepted = true;
                if (event.key === Qt.Key_Escape)
                    Services.Launcher.close();
                else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab || (ctrl && event.key === Qt.Key_J))
                    root.move(1);
                else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || (ctrl && event.key === Qt.Key_K))
                    root.move(-1);
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    if (list.count > 0 && !event.isAutoRepeat)
                        Services.Launcher.start(root.results[list.currentIndex]);
                } else
                    event.accepted = false;
            }

            Widgets.Label {
                anchors.verticalCenter: parent.verticalCenter
                visible: input.text === ""
                text: "Search"
                color: Theme.muted
                font.pixelSize: Theme.menuFontSize
            }
        }
    }

    ListView {
        id: list

        anchors.top: search.bottom
        anchors.topMargin: Theme.margin
        width: parent.width
        height: Theme.menuRowHeight * root.visibleRows
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0
        model: root.results

        delegate: Rectangle {
            id: row

            required property int index
            required property var modelData

            readonly property bool isSelected: ListView.isCurrentItem

            width: list.width
            height: Theme.menuRowHeight
            color: isSelected ? Theme.fg : "transparent"

            IconImage {
                id: icon
                x: Theme.margin
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 22
                source: Quickshell.iconPath(row.modelData.icon, true) || Quickshell.iconPath("application-x-executable", true)
            }

            Widgets.Label {
                id: name
                anchors.left: icon.right
                anchors.leftMargin: Theme.margin
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, row.width - x - Theme.margin)
                elide: Text.ElideRight
                text: row.modelData.name
                color: row.isSelected ? Theme.bg : Theme.fg
                font.pixelSize: Theme.menuFontSize
            }

            Widgets.Label {
                anchors.left: name.right
                anchors.leftMargin: Theme.margin
                anchors.right: parent.right
                anchors.rightMargin: Theme.margin
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                text: row.modelData.genericName
                color: row.isSelected ? Theme.bg : Theme.muted
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: list.currentIndex = row.index
                onClicked: Services.Launcher.start(row.modelData)
            }
        }

        Widgets.Label {
            anchors.centerIn: parent
            visible: list.count === 0
            text: "No results"
            color: Theme.muted
            font.pixelSize: Theme.menuFontSize
        }
    }
}
