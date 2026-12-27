// modules/Tray.qml

pragma ComponentBehavior: Bound

import "../theme"
import "../widgets" as Widgets
import QtQuick
import Quickshell.Services.SystemTray

Rectangle {
    id: root

    // Options (replaces Config.bar.tray.*)
    property bool compact: true
    property bool showBackground: true
    property bool expanded: false
    property var hiddenIcons: []

    // Sizing (replaces Tokens.*)
    readonly property int iconSize: 20
    readonly property int padding: showBackground ? 8 : 2
    readonly property int spacing: 6

    readonly property real contentWidth: {
        if (!compact)
            return layout.implicitWidth + padding * 2;
        if (expanded)
            return layout.implicitWidth + spacing + expandButton.width + padding * 2;
        return expandButton.width + padding * 2;
    }

    clip: true
    visible: items.count > 0
    implicitWidth: contentWidth
    implicitHeight: iconSize + padding * 2
    radius: height / 2
    color: showBackground ? Theme.hover : "transparent"

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Row {
        id: layout

        anchors.left: parent.left
        anchors.leftMargin: root.padding
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.spacing

        // Hidden items still receive mouse input at opacity 0, so disable them too
        opacity: root.expanded || !root.compact ? 1 : 0
        enabled: root.expanded || !root.compact

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }

        add: Transition {
            NumberAnimation {
                property: "scale"
                from: 0
                to: 1
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        move: Transition {
            NumberAnimation {
                property: "scale"
                to: 1
                duration: 200
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                properties: "x,y"
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Repeater {
            id: items

            model: SystemTray.items

            Widgets.TrayItem {
                iconSize: root.iconSize
            }
        }
    }

    Item {
        id: expandButton

        visible: root.compact
        width: root.iconSize
        height: root.iconSize
        anchors.right: parent.right
        anchors.rightMargin: root.padding
        anchors.verticalCenter: parent.verticalCenter

        Text {
            anchors.centerIn: parent
            text: "‹"
            color: Theme.fg
            font.pixelSize: 18
            rotation: root.expanded ? 180 : 0

            Behavior on rotation {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }
}
