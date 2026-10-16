pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root
    // the player to show: a playing one if any, else the first
    readonly property var active: {
        const ps = Mpris.players.values
        for (let i = 0; i < ps.length; i++) if (ps[i].isPlaying) return ps[i]
        return ps.length ? ps[0] : null
    }
    readonly property bool playing: active ? active.isPlaying : false
    readonly property real progress: (active && active.length > 0) ? Math.min(1, Math.max(0, active.position / active.length)) : 0
    property bool popupOpen: false
    property real anchorRight: 0        // x of the DP-1 media pill's right edge (popup aligns to it)
    property real phase: 0              // shared wave phase

    // dominant colour of the album art (set by ArtColor, used by the bar wave)
    property color dominant: "#b4befe"
    Behavior on dominant { ColorAnimation { duration: 700 } }

    function seekTo(f) { const p = active; if (p && p.canSeek && p.length > 0) p.position = f * p.length }
    function toggleShuffle() { const p = active; if (p && p.shuffleSupported) p.shuffle = !p.shuffle }
    function cycleLoop() {
        const p = active; if (!p || !p.loopSupported) return
        p.loopState = p.loopState === MprisLoopState.None ? MprisLoopState.Track
                    : p.loopState === MprisLoopState.Track ? MprisLoopState.Playlist : MprisLoopState.None
    }

    function fmt(sec) { sec = Math.max(0, Math.floor(sec)); return Math.floor(sec / 60) + ":" + String(sec % 60).padStart(2, "0") }

    Timer { interval: 33; repeat: true; running: root.playing; onTriggered: root.phase += 0.22 }
    Timer { interval: root.popupOpen ? 250 : 1000; repeat: true; running: root.playing; onTriggered: root.active.positionChanged() }

    IpcHandler {
        target: "media"
        function toggle(): void { root.popupOpen = !root.popupOpen }
    }
}
