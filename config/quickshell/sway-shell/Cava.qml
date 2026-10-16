pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Live audio spectrum from `cava` (raw ascii output). Runs while media is playing.
Singleton {
    id: root
    property var bars: []                 // 0..1 per bar
    property bool live: false             // true once real frames are arriving
    property real peak: 0.3               // slow auto-gain so quiet audio still fills the visual
    property int tick: 0                  // bumps every frame (for repaint hooks)
    // eases 0<->1 when playback stops/starts so the visuals wind down and spin up instead of cutting
    property real gain: Media.playing ? 1 : 0
    Behavior on gain { NumberAnimation { duration: 2400; easing.type: Easing.InOutSine } }
    onGainChanged: tick++
    readonly property bool wanted: Media.playing || gain > 0.01

    onWantedChanged: if (!wanted) { live = false; bars = [] }

    Process {
        running: root.wanted
        command: ["cava", "-p", Quickshell.shellDir + "/cava.conf"]
        stdout: SplitParser {
            onRead: data => {
                if (!Media.playing) return          // hold the last frame; gain fades it out
                const parts = data.split(";")
                const out = []
                for (let i = 0; i < parts.length; i++) {
                    const v = parseInt(parts[i])
                    if (!isNaN(v)) out.push(Math.min(1, v / 100))
                }
                let mx = 0
                for (let j = 0; j < out.length; j++) mx = Math.max(mx, out[j])
                root.peak = Math.max(0.25, mx, root.peak * 0.995)
                for (let j = 0; j < out.length; j++) out[j] = Math.min(1, out[j] / root.peak)
                if (out.length) { root.bars = out; root.live = true; root.tick++ }
            }
        }
    }
}
