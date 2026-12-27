// widgets/TrayItem.qml

import "../theme"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Widgets

MouseArea {
    id: root

    required property SystemTrayItem modelData
    property int iconSize: 20

    implicitWidth: iconSize
    implicitHeight: iconSize
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor

    onClicked: event => {
        if (event.button === Qt.MiddleButton) {
            root.modelData.secondaryActivate();
        } else if (event.button === Qt.LeftButton && !root.modelData.onlyMenu) {
            root.modelData.activate();
        } else if (root.modelData.hasMenu) {
            popup.visible = !popup.visible;
        }
    }

    IconImage {
        anchors.fill: parent
        source: root.modelData.icon
    }

    PopupWindow {
        id: popup

        visible: false
        color: "transparent"
        anchor.item: root
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom

        implicitWidth: panel.implicitWidth
        implicitHeight: panel.implicitHeight

        // Close when clicking anywhere outside the popup
        HyprlandFocusGrab {
            windows: [popup]
            active: popup.visible
            onCleared: popup.visible = false
        }

        // Always start at the top-level menu when reopening
        onVisibleChanged: if (visible)
            panel.current = root.modelData.menu

        Rectangle {
            id: panel

            // The menu (or submenu) currently being shown
            property var current: root.modelData.menu

            implicitWidth: Math.max(180, column.implicitWidth + 12)
            implicitHeight: column.implicitHeight + 12
            radius: 8
            color: Theme.bg
            border.color: Theme.border

            QsMenuOpener {
                id: opener
                menu: panel.current
            }

            ColumnLayout {
                id: column
                anchors.fill: parent
                anchors.margins: 6
                spacing: 2

                // "Back" row, only shown inside a submenu
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 26
                    radius: 4
                    visible: panel.current !== root.modelData.menu
                    color: backHover.hovered ? Theme.hover : "transparent"

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "‹  Back"
                        color: Theme.fg
                    }
                    HoverHandler {
                        id: backHover
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: panel.current = root.modelData.menu
                    }
                }

                Repeater {
                    model: opener.children

                    delegate: Rectangle {
                        id: entry

                        required property var modelData

                        Layout.fillWidth: true
                        implicitWidth: row.implicitWidth + 16
                        implicitHeight: entry.modelData.isSeparator ? 9 : 26
                        radius: 4
                        color: (hover.hovered && entry.modelData.enabled && !entry.modelData.isSeparator) ? Theme.hover : "transparent"

                        // Separator line
                        Rectangle {
                            visible: entry.modelData.isSeparator
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            height: 1
                            color: Theme.border
                        }

                        RowLayout {
                            id: row
                            visible: !entry.modelData.isSeparator
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            // Checkbox / radio marker
                            Text {
                                visible: entry.modelData.buttonType !== QsMenuButtonType.None
                                text: entry.modelData.checkState === Qt.Checked ? "✓" : " "
                                color: Theme.fg
                            }

                            IconImage {
                                visible: entry.modelData.icon !== ""
                                source: entry.modelData.icon
                                implicitWidth: 16
                                implicitHeight: 16
                            }

                            Text {
                                Layout.fillWidth: true
                                text: entry.modelData.text
                                color: entry.modelData.enabled ? Theme.fg : Theme.muted
                            }

                            // Submenu arrow
                            Text {
                                visible: entry.modelData.hasChildren
                                text: "›"
                                color: Theme.fg
                            }
                        }

                        HoverHandler {
                            id: hover
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: entry.modelData.enabled && !entry.modelData.isSeparator
                            onClicked: {
                                if (entry.modelData.hasChildren) {
                                    panel.current = entry.modelData;
                                } else {
                                    entry.modelData.triggered();
                                    popup.visible = false;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
