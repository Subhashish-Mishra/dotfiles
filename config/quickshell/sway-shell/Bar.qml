import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire

PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    readonly property var cfg: Theme.monitors[screen.name] ?? Theme.fallback

    anchors { top: true; left: true; right: true }
    margins { top: 6; left: 10; right: 10 }
    implicitHeight: 34
    color: "transparent"
    WlrLayershell.namespace: "qs-bar"

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool single: Quickshell.screens.length === 1     // Game layout: DP-1 carries everything
    readonly property int otherTray: {          // tray items except nm-applet (its icon lives on the HDMI bar)
        let n = 0; const v = SystemTray.items.values
        for (let i = 0; i < v.length; i++) if (v[i].id !== "nm-applet") n++
        return n
    }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Poll { id: stats; command: [Quickshell.shellDir + "/scripts/stats.sh"]; interval: 3000 }

    Loader {   // spectrum + media pill only on DP-1 (one animated surface instead of three)
        active: win.screen.name === "DP-1"
        anchors.fill: parent; z: -1
        sourceComponent: BarViz {}
    }

    // ---- left: modifier label + workspaces
    Row {
        id: left
        spacing: 6
        Pill {   // click: app menu (fuzzel) on this monitor
            clickable: true
            color: hovered ? Qt.lighter(win.cfg.accent, 1.15) : win.cfg.accent
            Behavior on color { ColorAnimation { duration: 150 } }
            Txt { text: win.cfg.label; font.bold: true; color: Theme.crust }
            onClicked: Quickshell.execDetached(["sh", "-c", "pkill -x fuzzel || fuzzel --output=" + win.screen.name])
        }
        Workspaces { mon: win.screen.name; accent: win.cfg.accent }
        Pill {   // monitor layout: Learn (3 monitors) <-> Game (DP-1 only)
            visible: win.screen.name === "DP-1"
            clickable: true
            color: hovered ? Theme.surface0 : Theme.pill
            Behavior on color { ColorAnimation { duration: 200 } }
            Txt { text: win.single ? "󰊖  Game" : "󰍹  Learn"; color: win.single ? Theme.peach : win.cfg.accent; font.bold: true }
            onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/sway/scripts/layout-mode.sh", "toggle"])
        }
    }

    // ---- center: focused window title
    Txt {
        anchors.centerIn: parent
        readonly property real room: 2 * Math.min(right.x - win.width / 2, win.width / 2 - (left.x + left.width)) - 40   // space left around the centre
        width: Math.max(0, Math.min(implicitWidth, 600, room))
        visible: room > 100
        elide: Text.ElideRight
        color: Theme.subtext
        text: Sway.title(win.screen.name) || "󰇄 desktop"
    }

    // ---- right
    Row {
        id: right
        anchors.right: parent.right
        spacing: 6

        Loader { active: win.screen.name === "DP-1"; visible: item !== null; width: item ? item.implicitWidth : 0; height: item ? item.implicitHeight : 0; sourceComponent: MediaPill { accent: win.cfg.accent; isMain: true } }

        Loader { active: win.screen && (win.screen.name === "DP-2" || (win.single && win.screen.name === "DP-1")); visible: item !== null; width: item ? item.implicitWidth : 0; height: item ? item.implicitHeight : 0; sourceComponent: StoragePills { accent: win.cfg.accent } }
        Loader { active: win.screen && (win.screen.name === "HDMI-A-1" || (win.single && win.screen.name === "DP-1")); visible: item !== null; width: item ? item.implicitWidth : 0; height: item ? item.implicitHeight : 0; sourceComponent: NetPills { accent: win.cfg.accent; screenName: win.screen.name; menuX: win.width - 330 } }

        Pill {
            clickable: true
            color: hovered ? Theme.surface0 : Theme.pill
            Behavior on color { ColorAnimation { duration: 200 } }
            Txt {
                color: Theme.peach
                text: win.sink && win.sink.audio ? (win.sink.audio.muted ? "󰝟 muted" : "󰕾 " + Math.round(win.sink.audio.volume * 100) + "%") : "󰕾"
            }
            onClicked: ev => ev.button === Qt.RightButton
                ? (win.sink.audio.muted = !win.sink.audio.muted)
                : Quickshell.execDetached(["pavucontrol"])
            onWheeled: ev => { if (win.sink && win.sink.audio) win.sink.audio.volume = Math.max(0, Math.min(1, win.sink.audio.volume + (ev.angleDelta.y > 0 ? 0.05 : -0.05))) }
        }

        Pill {
            visible: win.cfg.full; clickable: true
            color: hovered ? Theme.surface0 : Theme.pill
            Txt { color: Theme.green; text: " " + (stats.text.split(" ")[0] || "0") + "%" }
            onClicked: Quickshell.execDetached(["kitty", "--class", "floating-term", "htop"])
        }
        Pill {
            visible: win.cfg.full; clickable: true
            color: hovered ? Theme.surface0 : Theme.pill
            Txt { color: Theme.yellow; text: " " + (stats.text.split(" ")[1] || "0") + "%" }
            onClicked: Quickshell.execDetached(["kitty", "--class", "floating-term", "htop"])
        }

        // system tray (one instance; DP-1 only)
        Pill {
            visible: win.cfg.full && win.otherTray > 0
            spacing: 8
            Repeater {
                model: SystemTray.items
                delegate: Item {
                    id: tray
                    required property var modelData
                    height: 34
                    readonly property bool isNet: tray.modelData.id === "nm-applet"
                    visible: !isNet
                    width: isNet ? 0 : 20
                    IconImage { anchors.centerIn: parent; implicitSize: 18; source: tray.modelData.icon }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        // act on press (more forgiving than click); clicking the icon again closes the menu
                        onPressed: ev => {
                            if (ev.button === Qt.MiddleButton) tray.modelData.secondaryActivate()
                            else if (tray.modelData.hasMenu) {
                                if (TrayState.open && TrayState.item === tray.modelData) TrayState.close()
                                else TrayState.openFor(tray.modelData, tray.mapToItem(null, 0, 0).x + 20, win.screen.name)
                            }
                            else tray.modelData.activate()
                        }
                    }
                }
            }
        }

        Pill {
            clickable: true
            color: hovered ? Theme.surface0 : Theme.pill
            Txt { color: Theme.pink; text: "󰥔 " + Qt.formatDateTime(clock.date, "ddd dd MMM  hh:mm AP") }
            onClicked: Quickshell.execDetached(["gnome-calendar"])
        }

        Pill {
            visible: win.cfg.full
            clickable: true
            color: hovered ? Theme.surface1 : Theme.pill
            Behavior on color { ColorAnimation { duration: 250 } }
            Txt { text: "󰂚" }
            onClicked: ev => Quickshell.execDetached(["makoctl", ev.button === Qt.RightButton ? "restore" : "dismiss"])
        }
        Pill {
            visible: win.cfg.full
            clickable: true
            color: hovered ? Theme.red : Theme.pill
            Behavior on color { ColorAnimation { duration: 250 } }
            Txt { id: pg; text: "󰐥"; color: Theme.red }
            onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/sway/scripts/powermenu.sh"])
        }
    }
}
