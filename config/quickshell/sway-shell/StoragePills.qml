import QtQuick
import Quickshell

// DP-2: storage usage per mounted drive (fill = used space) + live disk read/write rate.
Row {
    id: root
    spacing: 6
    property color accent: "#62b6ff"
    Poll { id: drives; command: [Quickshell.shellDir + "/scripts/drives.sh"]; interval: 15000 }
    Poll { id: io;     command: [Quickshell.shellDir + "/scripts/diskio.sh"]; interval: 2000 }

    readonly property var list: drives.text.split("\n").filter(l => l.length > 0).map(l => {
        const f = l.split("|")
        const size = Number(f[3]), used = Number(f[4])
        return { mount: f[0], dev: f[1], fs: f[2], size: size, used: used, pct: size > 0 ? Math.round(100 * used / size) : 0, rm: f[5] === "1", label: f[6] || "", avail: Number(f[7]) }
    })

    Repeater {
        model: root.list
        delegate: Rectangle {
            id: dp
            required property var modelData
            readonly property color col: modelData.pct >= 90 ? Theme.red : (modelData.pct >= 75 ? Theme.yellow : Theme.green)
            height: 34; radius: 12; clip: true
            implicitWidth: txt.implicitWidth + 24
            width: implicitWidth
            color: hover.hovered ? Theme.surface0 : Theme.pill
            Item {   // used-space fill, cropped to the pill's rounded corners
                height: parent.height; width: parent.width * dp.modelData.pct / 100; clip: true
                Rectangle { width: dp.width; height: dp.height; radius: 12; color: Qt.alpha(dp.col, 0.28) }
            }
            Txt {
                id: txt
                anchors.centerIn: parent
                color: Theme.text
                text: (dp.modelData.rm ? "󱊟 " : "󰋊 ") + (dp.modelData.label || (dp.modelData.mount === "/" ? "/" : dp.modelData.mount.split("/").pop()))
                      + "  " + Fmt.size(dp.modelData.avail) + "/" + Fmt.size(dp.modelData.size) + "  " + dp.modelData.pct + "%"
            }
            HoverHandler { id: hover }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: ev => {
                    if (ev.button === Qt.RightButton && dp.modelData.rm) Quickshell.execDetached(["udisksctl", "unmount", "-b", dp.modelData.dev])
                    else Quickshell.execDetached(["nautilus", dp.modelData.mount])
                }
            }
        }
    }

    Rectangle {   // disk throughput
        height: 34; radius: 12; color: Theme.pill
        implicitWidth: ioTxt.implicitWidth + 24
        Txt {
            id: ioTxt
            anchors.centerIn: parent
            readonly property var v: io.text.split(" ")
            text: "󰋊 R " + Fmt.rate(v[0] || 0) + "   W " + Fmt.rate(v[1] || 0)
            color: Theme.sky
        }
    }
}
