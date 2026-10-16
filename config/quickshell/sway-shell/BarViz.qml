import QtQuick
import QtQuick.Shapes

// Three overlapping "mountain" spectrum layers behind the bar, in the album art's dominant colour (fed by Cava).
// GPU scene-graph shapes, not Canvas.
Item {
    id: root
    property color accent: Media.dominant
    opacity: Cava.live ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 500 } }

    ArtColor {}

    readonly property int steps: 96
    // per layer: stretch of the spectrum, direction, height scale, fill alpha
    readonly property var layers: [
        { stretch: 1.00, rev: false, h: 1.00, a: 0.22 },
        { stretch: 0.78, rev: true,  h: 0.78, a: 0.32 },
        { stretch: 0.55, rev: false, h: 0.52, a: 0.55 }
    ]
    property var p0: []
    property var p1: []
    property var p2: []

    function rebuild() {
        const b = Cava.bars, n = b.length
        if (n < 2 || width <= 0) return
        const g = Cava.gain, H = height
        const out = []
        for (const L of layers) {
            const pts = [Qt.point(0, H)]
            for (let i = 0; i <= steps; i++) {
                const u = i / steps
                const m = Math.min(1, (L.rev ? 1 - u : u) * L.stretch * 1.0 + (1 - L.stretch) * 0.5)
                const pos = Math.min(1, Math.max(0, m)) * (n - 1), k = Math.floor(pos), r = pos - k
                const v = Math.pow(b[k] * (1 - r) + b[Math.min(n - 1, k + 1)] * r, 0.85) * g
                const env = Math.pow(Math.sin(Math.PI * u), 0.35)      // soft taper at both ends
                pts.push(Qt.point(u * width, H - Math.min(1, v * 1.1) * H * L.h * env))
            }
            pts.push(Qt.point(width, H))
            out.push(pts)
        }
        p0 = out[0]; p1 = out[1]; p2 = out[2]
    }
    Connections { target: Cava; function onTickChanged() { root.rebuild() } }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.GeometryRenderer
        ShapePath { strokeWidth: -1; fillColor: Qt.alpha(root.accent, root.layers[0].a); PathPolyline { path: root.p0 } }
        ShapePath { strokeWidth: -1; fillColor: Qt.alpha(root.accent, root.layers[1].a); PathPolyline { path: root.p1 } }
        ShapePath { strokeWidth: -1; fillColor: Qt.alpha(root.accent, root.layers[2].a); PathPolyline { path: root.p2 } }
    }
}
