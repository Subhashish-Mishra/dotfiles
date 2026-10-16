import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

// HDMI-A-1: everything network -- connection + IP (click: network menu, right-click: connection editor),
// live down/up speed, ping latency.
Row {
    id: root
    spacing: 6
    property string screenName: "HDMI-A-1"
    property color accent: "#4dffa0"
    property real menuX: 1920 - 310
    Poll { id: info;  command: [Quickshell.shellDir + "/scripts/netinfo.sh"];  interval: 10000 }
    Poll { id: speed; command: [Quickshell.shellDir + "/scripts/netspeed.sh"]; interval: 2000 }

    readonly property var f: info.text.split("|")          // iface|type|connection|ip|ping|signal
    readonly property bool offline: f[2] === "offline" || !f[3]
    readonly property var sp: speed.text.split(" ")
    readonly property real ping: Number(f[4])

    function nmItem() {
        const items = SystemTray.items.values
        for (let i = 0; i < items.length; i++) if (items[i].id === "nm-applet") return items[i]
        return null
    }
    function openMenu() { const it = nmItem(); if (it) TrayState.openFor(it, root.menuX, root.screenName) }

    Pill {
        clickable: true
        color: hovered ? Theme.surface0 : Theme.pill
        Txt {
            color: root.offline ? Theme.red : root.accent
            text: root.offline ? "󰖪 offline"
                : ((root.f[1] === "wifi" ? "󰖩 " : "󰈀 ") + (root.f[1] === "wifi" && root.f[2] ? root.f[2] + " " + (root.f[5] ? root.f[5] + "%" : "") + "  " : root.f[0] + "  ") + root.f[3])
        }
        onClicked: ev => ev.button === Qt.RightButton ? Quickshell.execDetached(["nm-connection-editor"]) : root.openMenu()
    }
    Pill {
        Txt { color: Theme.green; text: "󰇚 " + Fmt.rate(root.sp[0] || 0) }
        Txt { color: Theme.subtext; text: "  " }
        Txt { color: Theme.peach; text: "󰕒 " + Fmt.rate(root.sp[1] || 0) }
    }
    Pill {
        visible: !root.offline
        Txt {
            color: isNaN(root.ping) ? Theme.red : (root.ping < 50 ? Theme.green : (root.ping < 150 ? Theme.yellow : Theme.red))
            text: "󰓅 " + (isNaN(root.ping) ? "--" : root.ping + " ms")
        }
    }
}
