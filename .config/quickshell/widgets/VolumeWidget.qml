// widgets/VolumeWidget.qml
// Scroll to change the volume, click to open the mixer

import Quickshell
import Quickshell.Services.Pipewire

BarItem {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink && sink.ready ? sink.audio : null
    readonly property int percent: audio ? Math.round(audio.volume * 100) : 0

    visible: !!audio
    interactive: true
    text: !audio || audio.muted ? "\u{f026}" : percent + "% " + (percent < 50 ? "\u{f027}" : "\u{f028}")
    tooltip: sink ? sink.description : ""

    onClicked: Quickshell.execDetached(["pavucontrol"])
    onScrolled: steps => {
        if (audio)
            audio.volume = Math.max(0, Math.min(1, (percent + steps) / 100));
    }

    // Volume and mute are only available while the sink is tracked
    PwObjectTracker {
        objects: [root.sink]
    }
}
