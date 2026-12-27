// modules/OSD.qml
// Short popup when the volume, microphone or brightness changes

import "../services" as Services
import "../theme"
import "../widgets" as Widgets
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland

PanelWindow {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    property string icon: ""
    property string label: ""
    property real level: 0 // 0 to 1

    function show(icon: string, level: real, label: string): void {
        root.icon = icon;
        root.level = Math.max(0, Math.min(1, level));
        root.label = label;
        hide.restart();
    }

    function showVolume(): void {
        if (settle.running || !sink?.audio)
            return;
        const volume = sink.audio.volume;
        const percent = Math.round(volume * 100);
        if (sink.audio.muted)
            show("\u{f026}", 0, "Muted");
        else
            show(percent < 50 ? "\u{f027}" : "\u{f028}", volume, percent + "%");
    }

    function showMicrophone(): void {
        if (settle.running || !source?.audio)
            return;
        const muted = source.audio.muted;
        show(muted ? "\u{f131}" : "\u{f130}", muted ? 0 : source.audio.volume, muted ? "Muted" : Math.round(source.audio.volume * 100) + "%");
    }

    // A device that just appeared reports its volume, which isn't a change
    onSinkChanged: settle.restart()
    onSourceChanged: settle.restart()

    visible: hide.running
    screen: Services.Screens.focused
    color: "transparent"
    implicitWidth: 260
    implicitHeight: 46
    exclusionMode: ExclusionMode.Ignore
    mask: Region {} // Clicks go through
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-osd"

    anchors.bottom: true
    margins.bottom: 100

    Timer {
        id: hide
        interval: 1500
    }

    Timer {
        id: settle
        interval: 1000
        running: true
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    Connections {
        target: root.sink?.audio ?? null

        function onVolumesChanged() {
            root.showVolume();
        }

        function onMutedChanged() {
            root.showVolume();
        }
    }

    // Only mute: some apps adjust the microphone volume by themselves
    Connections {
        target: root.source?.audio ?? null

        function onMutedChanged() {
            root.showMicrophone();
        }
    }

    Connections {
        target: Services.Brightness

        function onChanged() {
            const level = Services.Brightness.level;
            root.show("\u{f00e0}", level, Math.round(level * 100) + "%");
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bg
        border.color: Theme.border

        Widgets.Label {
            id: icon
            x: 14
            width: 24
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.pixelSize: Theme.menuIconSize
        }

        Rectangle {
            anchors.left: icon.right
            anchors.right: value.left
            anchors.verticalCenter: parent.verticalCenter
            height: 6
            color: Theme.hover

            Rectangle {
                width: parent.width * root.level
                height: parent.height
                color: Theme.fg
            }
        }

        Widgets.Label {
            id: value
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 48
            horizontalAlignment: Text.AlignRight
            text: root.label
        }
    }
}
