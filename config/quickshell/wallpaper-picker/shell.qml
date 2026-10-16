import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// On-demand wallpaper picker: thumbnails, big preview of the hovered image, per-monitor target.
// Launched by ~/.config/sway/scripts/wallpaper.sh pick (own quickshell instance, independent of the bar).
ShellRoot {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: Quickshell.env("WP_DIR") || (home + "/Pictures/Wallpapers")
    readonly property string startOut: Quickshell.env("WP_OUTPUT")
    readonly property var outputs: ["DP-1", "DP-2", "HDMI-A-1"]
    property string target: startOut || "DP-1"        // output name or "all"
    property string hovered: ""
    property int rev: 0                               // bumps after each apply (refreshes chip thumbnails)
    property string query: ""

    readonly property color bg:    Qt.rgba(0.07, 0.07, 0.11, 0.97)
    readonly property color card:  "#1e1e2e"
    readonly property color text:  "#cdd6f4"
    readonly property color dim:   "#7f849c"
    readonly property color accent: ({ "DP-1": "#d0a8ff", "DP-2": "#62b6ff", "HDMI-A-1": "#4dffa0" })[target] || "#f9e2af"

    ListModel { id: all }
    ListModel { id: shown }
    function refilter() {
        shown.clear()
        const q = query.toLowerCase()
        for (let i = 0; i < all.count; i++) {
            const f = all.get(i).file
            if (!q || f.toLowerCase().indexOf(q) >= 0) shown.append({ file: f })
        }
    }
    onQueryChanged: refilter()

    Process {
        running: true
        command: ["sh", "-c", "find -L '" + root.dir + "' '" + root.home + "/.config/sway/wallpapers' -maxdepth 2 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \\) 2>/dev/null | sort"]
        stdout: SplitParser { onRead: d => { if (d) { all.append({ file: d }); root.refilter() } } }
    }
    function apply(file) {
        Quickshell.execDetached([root.home + "/.config/sway/scripts/wallpaper.sh", "set", root.target, file])
        refreshTimer.restart()
    }
    Timer { id: refreshTimer; interval: 400; onTriggered: root.rev++ }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            visible: modelData.name === (root.startOut || "DP-1")
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: Qt.rgba(0, 0, 0, 0.45)
            WlrLayershell.namespace: "wallpaper-picker"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

            Rectangle {
                id: panel
                anchors.centerIn: parent
                width: Math.min(1240, parent.width - 80); height: Math.min(700, parent.height - 80)
                radius: 20; color: root.bg
                border.width: 2; border.color: root.accent
                Behavior on border.color { ColorAnimation { duration: 200 } }
                focus: true
                Keys.onEscapePressed: Qt.quit()
                MouseArea { anchors.fill: parent }   // swallow clicks

                // ---- header: target chips + search
                Row {
                    id: chips
                    x: 20; y: 18; spacing: 10
                    Repeater {
                        model: root.outputs.concat(["all"])
                        delegate: Rectangle {
                            required property string modelData
                            readonly property bool on: root.target === modelData
                            width: modelData === "all" ? 90 : 170; height: 64; radius: 12
                            color: on ? Qt.rgba(1, 1, 1, 0.10) : root.card
                            border.width: on ? 2 : 0
                            border.color: ({ "DP-1": "#d0a8ff", "DP-2": "#62b6ff", "HDMI-A-1": "#4dffa0" })[modelData] || "#f9e2af"
                            Row {
                                anchors.fill: parent; anchors.margins: 8; spacing: 8
                                Image {
                                    visible: modelData !== "all"
                                    width: 80; height: 48; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false
                                    sourceSize.width: 160; sourceSize.height: 96
                                    source: modelData === "all" ? "" : "file://" + root.home + "/.config/sway/wallpaper-" + modelData + ".png?" + root.rev
                                }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: modelData === "all" ? "󰍹  All" : modelData; color: root.text; font.pixelSize: 13; font.bold: on }
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.target = modelData }
                        }
                    }
                    Rectangle {
                        width: 250; height: 64; radius: 12; color: root.card
                        Text { anchors.centerIn: parent; visible: search.text === ""; text: "󰍉  type to filter"; color: root.dim; font.pixelSize: 13 }
                        TextInput {
                            id: search
                            anchors.fill: parent; anchors.margins: 14; verticalAlignment: TextInput.AlignVCenter
                            color: root.text; font.pixelSize: 14; clip: true
                            onTextChanged: root.query = text
                            Keys.onEscapePressed: Qt.quit()
                            Keys.onDownPressed: grid.forceActiveFocus()
                            Keys.onReturnPressed: if (shown.count > 0) root.apply(shown.get(0).file)
                            Component.onCompleted: forceActiveFocus()
                        }
                    }
                }

                // ---- thumbnails
                GridView {
                    id: grid
                    x: 20; y: 100
                    width: 760; height: panel.height - 120
                    cellWidth: 190; cellHeight: 112
                    clip: true
                    model: shown
                    keyNavigationEnabled: true
                    boundsBehavior: Flickable.StopAtBounds
                    onCurrentIndexChanged: if (currentItem) root.hovered = shown.get(currentIndex).file
                    Keys.onReturnPressed: if (currentIndex >= 0) root.apply(shown.get(currentIndex).file)
                    Keys.onEscapePressed: Qt.quit()
                    Keys.onTabPressed: { const o = root.outputs.concat(["all"]); root.target = o[(o.indexOf(root.target) + 1) % o.length] }
                    delegate: Item {
                        required property string file
                        required property int index
                        width: 190; height: 112
                        Rectangle {
                            anchors.fill: parent; anchors.margins: 4; radius: 10; color: root.card; clip: false
                            border.width: (ma.containsMouse || grid.currentIndex === index) ? 2 : 0
                            border.color: root.accent
                            Image {
                                id: img
                                anchors.fill: parent; anchors.margins: 2
                                source: "file://" + file
                                sourceSize.width: 320; sourceSize.height: 200
                                fillMode: Image.PreserveAspectCrop; asynchronous: true
                                opacity: status === Image.Ready ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: 150 } }
                            }
                            MouseArea {
                                id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onEntered: { root.hovered = file; grid.currentIndex = index }
                                onClicked: root.apply(file)
                            }
                        }
                    }
                }

                // ---- big preview
                Column {
                    x: 800; y: 100
                    width: panel.width - 820
                    spacing: 10
                    Rectangle {
                        width: parent.width; height: width * 9 / 16; radius: 12; color: root.card; clip: true
                        Image {
                            anchors.fill: parent
                            source: root.hovered ? "file://" + root.hovered : ""
                            sourceSize.width: 1000; sourceSize.height: 600
                            fillMode: Image.PreserveAspectCrop; asynchronous: true
                        }
                    }
                    Text { width: parent.width; elide: Text.ElideMiddle; color: root.text; font.pixelSize: 13; font.bold: true
                           text: root.hovered ? root.hovered.split("/").pop() : "hover an image to preview" }
                    Text { color: root.dim; font.pixelSize: 12; wrapMode: Text.Wrap; width: parent.width
                           text: "Target: " + (root.target === "all" ? "all monitors" : root.target) + "\nClick / Enter apply  ·  Tab switch monitor  ·  ↑↓←→ browse  ·  Esc close" }
                }
            }
        }
    }
}
