// widgets/BarItem.qml
// Text on an optional background. Base for every simple module in the bar.

import "../theme"
import QtQuick

Rectangle {
    id: root

    property alias text: label.text
    property alias textColor: label.color
    property alias textSize: label.font.pixelSize
    property bool interactive: false

    signal clicked
    signal scrolled(int steps)

    implicitWidth: label.implicitWidth + Theme.padding * 2
    implicitHeight: Theme.itemHeight
    color: "transparent"

    Label {
        id: label
        anchors.centerIn: parent
    }

    MouseArea {
        // Touchpads send many small deltas. One wheel notch is 120
        property int pending: 0

        anchors.fill: parent
        enabled: root.interactive
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onWheel: event => {
            pending += event.angleDelta.y;
            const steps = Math.trunc(pending / 120);
            pending -= steps * 120;
            if (steps !== 0)
                root.scrolled(steps);
        }
    }
}
