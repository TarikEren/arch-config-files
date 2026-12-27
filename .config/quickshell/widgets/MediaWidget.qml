// widgets/MediaWidget.qml
// Hidden when nothing can be played. Click the title to play or pause

import "../services" as Services
import QtQuick.Layouts

RowLayout {
    id: root

    readonly property var player: Services.Media.player
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""

    function togglePlaying(): void {
        if (player.canTogglePlaying)
            player.togglePlaying();
    }

    visible: title !== ""
    spacing: 0

    BarItem {
        interactive: root.player?.canGoPrevious ?? false
        opacity: interactive ? 1 : 0.4
        text: "\u{f04ae}"
        textSize: 16
        onClicked: root.player.previous()
    }

    BarItem {
        interactive: root.player?.canTogglePlaying ?? false
        opacity: interactive ? 1 : 0.4
        text: root.player?.isPlaying ? "\u{f03e4}" : "\u{f040a}"
        textSize: 16
        onClicked: root.togglePlaying()
    }

    BarItem {
        interactive: root.player?.canGoNext ?? false
        opacity: interactive ? 1 : 0.4
        text: "\u{f04ad}"
        textSize: 16
        onClicked: root.player.next()
    }

    BarItem {
        interactive: true
        maxTextWidth: 220
        text: root.title + (root.artist ? " - " + root.artist : "")
        tooltip: [root.title, root.artist, root.player?.trackAlbum, root.player?.identity].filter(line => line).join("\n")
        onClicked: root.togglePlaying()
    }
}
