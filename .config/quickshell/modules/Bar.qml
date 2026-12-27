// modules/Bar.qml

import "../theme"
import "../widgets" as Widgets
import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var modelData

    screen: modelData
    color: Theme.bg
    implicitHeight: Theme.barHeight

    anchors {
        left: true
        right: true
        top: true
    }

    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: Theme.margin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing

        Widgets.MenuButton {}
        Workspaces {}
        Widgets.MediaWidget {}
    }

    // Anchored to the bar, so the width of the other groups can't push it off-centre
    Clock {
        anchors.centerIn: parent
    }

    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: Theme.margin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing

        Hardware {}
        Widgets.VolumeWidget {}
        Widgets.NetworkWidget {}
        Widgets.NotificationButton {}
        Tray {
            showBackground: false
        }
    }
}
