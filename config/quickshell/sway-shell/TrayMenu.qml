import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import Quickshell.Widgets

// Custom-styled tray menu (replaces the native QsMenuAnchor popup): rounded dark card, accent hover, submenus.
Scope {
    id: root
    readonly property var dp1: {     // the screen the menu belongs to (named dp1 for historical reasons)
        const ss = Quickshell.screens
        for (let i = 0; i < ss.length; i++) if (ss[i].name === TrayState.screenName) return ss[i]
        return null
    }
    readonly property color accent: Theme.monitors["DP-1"].accent

    // `qs -c sway-shell ipc call tray toggle` -- open/close the nm-applet menu from a keybind
    function openItem(want) {
        const items = SystemTray.items.values
        for (let i = 0; i < items.length; i++)
            if (items[i].id === want && items[i].hasMenu) { TrayState.openFor(items[i], Quickshell.screens.length > 1 ? 1920 - 310 : 2560 - 330, Quickshell.screens.length > 1 ? "HDMI-A-1" : "DP-1"); return }
    }
    IpcHandler {
        target: "tray"
        function toggle(): void { if (TrayState.open) TrayState.close(); else root.openItem("nm-applet") }
    }

    PanelWindow {   // click-away
        visible: TrayState.open
        screen: root.dp1
        anchors { top: true; bottom: true; left: true; right: true }
        margins.top: 46
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-catcher"
        WlrLayershell.layer: WlrLayer.Top
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: TrayState.close() }
    }

    PanelWindow {
        visible: TrayState.open
        screen: root.dp1
        anchors { top: true; left: true }
        margins.top: 46
        margins.left: Math.max(10, Math.min((root.dp1 ? root.dp1.width : 2560) - 300, TrayState.anchorX - 145))
        implicitWidth: 290
        implicitHeight: Math.max(60, card.height + 10)
        mask: Region { item: card }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-traymenu"
        WlrLayershell.layer: WlrLayer.Overlay

        QsMenuOpener { id: opener; menu: TrayState.current }

        Rectangle {
            id: card
            x: 5; y: 0
            width: 280
            height: col.implicitHeight + 16
            radius: 14
            color: Qt.rgba(0.118, 0.118, 0.180, 0.96)
            border.width: 2; border.color: root.accent

            Column {
                id: col
                x: 8; y: 8
                width: parent.width - 16
                spacing: 2

                // submenu header
                Rectangle {
                    visible: TrayState.stack.length > 0
                    width: parent.width; height: visible ? 32 : 0; radius: 8
                    color: bk.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                    Txt { anchors.verticalCenter: parent.verticalCenter; x: 10; text: "󰁍  Back"; color: root.accent }
                    MouseArea { id: bk; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: TrayState.back() }
                }

                Repeater {
                    model: opener.children
                    delegate: Item {
                        id: row
                        required property var modelData
                        readonly property bool sep: modelData.isSeparator
                        width: col.width
                        height: sep ? 9 : 34
                        visible: sep || modelData.text !== ""
                        Rectangle { visible: row.sep; anchors.centerIn: parent; width: parent.width - 16; height: 1; color: "#45475a" }
                        Rectangle {
                            visible: !row.sep
                            anchors.fill: parent; radius: 8
                            color: (ma.containsMouse && row.modelData.enabled) ? root.accent : "transparent"
                            Behavior on color { ColorAnimation { duration: 100 } }
                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 10; spacing: 8
                                width: parent.width - 20
                                Txt {   // check / radio mark
                                    width: 14
                                    text: row.modelData.checkState === Qt.Checked ? "󰄬" : ""
                                    color: ma.containsMouse ? Theme.crust : root.accent
                                }
                                IconImage {
                                    visible: row.modelData.icon !== ""
                                    implicitSize: 16
                                    source: row.modelData.icon
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Txt {
                                    width: parent.width - 60
                                    elide: Text.ElideRight
                                    text: row.modelData.text.replace(/_/g, "")
                                    color: !row.modelData.enabled ? "#6c7086" : (ma.containsMouse ? Theme.crust : Theme.text)
                                }
                            }
                            Txt { visible: row.modelData.hasChildren; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                                  text: "󰅂"; color: ma.containsMouse ? Theme.crust : Theme.subtext }
                            MouseArea {
                                id: ma; anchors.fill: parent; hoverEnabled: true
                                cursorShape: row.modelData.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    if (!row.modelData.enabled) return
                                    if (row.modelData.hasChildren) TrayState.push(row.modelData)
                                    else { row.modelData.triggered(); TrayState.close() }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
