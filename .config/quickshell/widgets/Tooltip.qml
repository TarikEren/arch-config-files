// widgets/Tooltip.qml
// Popup below an item. Put any content inside it.

import "../theme"
import QtQuick
import Quickshell

PopupWindow {
    id: root

    required property Item target
    property bool shown: false
    default property alias content: holder.data

    // Wait a moment, so that moving across the bar doesn't flash popups
    onShownChanged: {
        if (shown) {
            delay.start();
        } else {
            delay.stop();
            visible = false;
        }
    }

    visible: false
    color: "transparent"
    anchor.item: target
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    implicitWidth: panel.implicitWidth
    implicitHeight: panel.implicitHeight
    mask: Region {} // Never takes the mouse away from the bar

    Timer {
        id: delay
        interval: 400
        onTriggered: root.visible = true
    }

    Rectangle {
        id: panel

        anchors.fill: parent
        implicitWidth: holder.childrenRect.width + Theme.margin * 2
        implicitHeight: holder.childrenRect.height + Theme.margin * 2
        color: Theme.bg
        border.color: Theme.border

        Item {
            id: holder
            x: Theme.margin
            y: Theme.margin
        }
    }
}
