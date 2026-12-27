// services/Media.qml

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: media

    readonly property var players: Mpris.players.values
    readonly property var playing: players.find(p => p.isPlaying) ?? null
    // Whatever is playing, otherwise whatever played last
    readonly property var player: playing ?? (players.includes(lastPlayed) ? lastPlayed : players[0]) ?? null

    property var lastPlayed: null

    onPlayingChanged: if (playing)
        lastPlayed = playing
}
