import QtQuick

// Samples the current album art down to one bright dominant colour -> Media.dominant.
Canvas {
    width: 16; height: 16; opacity: 0.01
    readonly property string src: Media.active ? Media.active.trackArtUrl : ""
    onSrcChanged: { if (src) loadImage(src); else Media.dominant = "#b4befe" }
    Component.onCompleted: if (src) loadImage(src)
    onImageLoaded: requestPaint()
    onPaint: {
        if (!src || !isImageLoaded(src)) return
        const ctx = getContext("2d")
        ctx.clearRect(0, 0, 16, 16)
        ctx.drawImage(src, 0, 0, 16, 16)
        const d = ctx.getImageData(0, 0, 16, 16).data
        let r = 0, g = 0, b = 0, w = 0
        for (let i = 0; i < d.length; i += 4) {
            const mx = Math.max(d[i], d[i + 1], d[i + 2]), mn = Math.min(d[i], d[i + 1], d[i + 2])
            const wt = 0.05 + (mx - mn) / 255            // favour colourful pixels over greys
            r += d[i] * wt; g += d[i + 1] * wt; b += d[i + 2] * wt; w += wt
        }
        if (w <= 0) return
        const c = Qt.rgba(r / w / 255, g / w / 255, b / w / 255, 1)
        // keep (boosted) saturation but never invent colour: greyscale art stays grey
        const grey = c.hslHue < 0 || c.hslSaturation < 0.08
        Media.dominant = Qt.hsla(grey ? 0 : c.hslHue, grey ? 0 : Math.min(0.9, c.hslSaturation * 1.3), 0.68, 1)
    }
}
