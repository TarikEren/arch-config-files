// widgets/CenteredPopup.qml
// Panel in the middle of the focused monitor. Takes the keyboard while it's open

import "../services" as Services
import "../theme"
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    default property alias content: panel.data
    property real panelWidth: Theme.menuWidth
    property real panelHeight: 0

    signal dismissed

    screen: Services.Screens.focused
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // Covers the screen, so that a click outside of the panel closes it
    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissed()
    }

    Rectangle {
        anchors.centerIn: parent
        width: root.panelWidth
        height: root.panelHeight
        color: Theme.bg
        border.color: Theme.border

        // Clicks between the items shouldn't close the panel
        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: panel
            anchors.fill: parent
            anchors.margins: Theme.margin
        }
    }
}
