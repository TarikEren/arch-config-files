// widgets/BarItem.qml
// Text on an optional background. Base for every simple module in the bar.

import "../theme"
import QtQuick

Rectangle {
    id: root

    property alias text: label.text
    property alias textColor: label.color
    property alias textSize: label.font.pixelSize
    property real maxTextWidth: Infinity
    property string tooltip: ""
    property bool interactive: false
    readonly property alias hovered: hover.hovered

    signal clicked
    signal rightClicked
    signal scrolled(int steps)

    implicitWidth: label.width + Theme.padding * 2
    implicitHeight: Theme.itemHeight
    color: "transparent"

    Label {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, root.maxTextWidth)
        elide: Text.ElideRight
    }

    HoverHandler {
        id: hover
    }

    Tooltip {
        target: root
        shown: root.hovered && root.tooltip !== ""

        Label {
            text: root.tooltip
        }
    }

    MouseArea {
        // Touchpads send many small deltas. One wheel notch is 120
        property int pending: 0

        anchors.fill: parent
        enabled: root.interactive
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            if (event.button === Qt.RightButton)
                root.rightClicked();
            else
                root.clicked();
        }
        onWheel: event => {
            pending += event.angleDelta.y;
            const steps = Math.trunc(pending / 120);
            pending -= steps * 120;
            if (steps !== 0)
                root.scrolled(steps);
        }
    }
}
