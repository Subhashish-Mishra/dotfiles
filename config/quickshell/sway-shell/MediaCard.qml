import QtQuick

// Media card. Hybrid: wavy-card layout + mountain-wave progress + blurred album-art backdrop.
Rectangle {
    id: card
    readonly property var p: Media.active
    readonly property color accent: Theme.monitors["DP-1"].accent
    property real t: 1                      // 0 = bar pill, 1 = full card
    readonly property real fullH: col.implicitHeight + 36
    width: 320 + 100 * t
    height: 34 + (fullH - 34) * t
    radius: 12 + 6 * t
    color: "transparent"
    clip: true

    Rectangle { anchors.fill: parent; radius: card.radius; color: Qt.rgba(0.118, 0.118, 0.180, 0.96) }
    RoundArt { anchors.fill: parent; radius: card.radius; blurred: true; opacity: Math.min(1, card.t * 2) }
    Rectangle { anchors.fill: parent; radius: card.radius; color: Qt.rgba(0.05, 0.05, 0.09, 0.45); opacity: Math.min(1, card.t * 2) }

    // pill-state label, fades out as the card opens
    Txt {
        anchors.centerIn: parent; width: parent.width - 24; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
        text: card.p ? (card.p.trackTitle || card.p.identity) : ""
        opacity: Math.max(0, 1 - card.t * 4)
    }

    // top strip (pill area) closes the popup
    MouseArea { x: 0; y: 0; width: parent.width; height: 18; cursorShape: Qt.PointingHandCursor; onClicked: Media.popupOpen = false }

    Rectangle { anchors.fill: parent; radius: card.radius; color: "transparent"; border.width: 2; border.color: card.accent; z: 10 }

    Column {
        id: col
        x: 18; y: 18
        width: 384
        opacity: Math.max(0, (card.t - 0.7) / 0.3)
        spacing: 12
        Row {
            spacing: 16
            RoundArt { width: 120; height: 120; radius: 14 }
            Column {
                width: 220
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Txt { text: (Media.playing ? "󰎇  " : "󰏤  ") + (card.p ? card.p.identity : ""); color: card.accent; font.pixelSize: 12 }
                Txt { width: parent.width; elide: Text.ElideRight; text: card.p ? card.p.trackTitle : "Nothing playing"; font.pixelSize: 17; font.bold: true }
                Txt { width: parent.width; elide: Text.ElideRight; text: card.p ? card.p.trackArtist : ""; color: Theme.pink }
                Txt { width: parent.width; elide: Text.ElideRight; text: card.p ? card.p.trackAlbum : ""; color: Theme.overlay0; font.pixelSize: 12 }
            }
        }
        SeekBar {
            width: parent.width
            accent: card.accent; value: Media.progress
            onSeeked: f => Media.seekTo(f)
        }
        Item {
            width: parent.width; height: 14
            Txt { text: card.p ? Media.fmt(card.p.position) : "0:00"; color: Theme.overlay0; font.pixelSize: 11 }
            Txt { anchors.right: parent.right; text: card.p ? Media.fmt(card.p.length) : "0:00"; color: Theme.overlay0; font.pixelSize: 11 }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Repeater {
                model: ["shuffle", "prev", "play", "next", "loop"]
                delegate: Rectangle {
                    required property string modelData
                    readonly property bool main: modelData === "play"
                    width: main ? 52 : 44; height: 38; radius: 14
                    color: main ? (b.containsMouse ? Qt.lighter(card.accent, 1.15) : card.accent) : (b.containsMouse ? Qt.rgba(1,1,1,0.28) : Qt.rgba(1,1,1,0.16))
                    scale: b.pressed ? 0.92 : 1
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on scale { NumberAnimation { duration: 100 } }
                    Txt {
                        anchors.centerIn: parent; font.pixelSize: 20
                        color: main ? Theme.crust : Theme.text
                        text: ({ shuffle: "󰒟", prev: "󰒮", play: Media.playing ? "󰏤" : "󰐊", next: "󰒭", loop: "󰑖" })[modelData]
                    }
                    MouseArea {
                        id: b; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const p = card.p; if (!p) return
                            if (modelData === "prev") p.previous(); else if (modelData === "next") p.next()
                            else if (modelData === "play") p.togglePlaying()
                            else if (modelData === "shuffle") Media.toggleShuffle(); else Media.cycleLoop()
                        }
                    }
                }
            }
        }
    }
}
