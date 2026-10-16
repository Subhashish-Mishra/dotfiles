import QtQuick
import Quickshell

Pill {
    id: root
    required property string mon
    required property color accent
    pad: 4

    Repeater {
        model: Sway.ws(root.mon)
        delegate: Item {
            id: cell
            required property var modelData
            readonly property bool focused: modelData.cls.indexOf("focused") >= 0
            readonly property bool visibleWs: modelData.cls.indexOf("visible") >= 0
            readonly property bool occ: modelData.cls.indexOf("occ") >= 0
            readonly property bool urgent: modelData.cls.indexOf("urgent") >= 0
            width: lbl.implicitWidth + 16 + 4
            height: 34

            Rectangle {
                anchors.fill: parent
                anchors.margins: 4
                anchors.leftMargin: 2; anchors.rightMargin: 2
                radius: 9
                color: cell.urgent ? Theme.red
                     : cell.focused ? root.accent
                     : cell.visibleWs ? Qt.alpha(root.accent, 0.25)
                     : mouse.containsMouse ? Theme.surface1 : "transparent"
                Behavior on color { ColorAnimation { duration: 250 } }

                Rectangle {   // underline for workspaces that have windows
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 2; radius: 1
                    width: (cell.occ && !cell.focused) || cell.visibleWs ? parent.width : 0
                    color: cell.visibleWs ? root.accent : (cell.occ ? root.accent : "transparent")
                    Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                }
                Txt {
                    id: lbl
                    anchors.centerIn: parent
                    text: cell.modelData.label
                    font.bold: cell.focused || cell.visibleWs
                    color: cell.focused || cell.urgent ? Theme.crust
                         : cell.visibleWs ? "#ffffff"
                         : cell.occ ? Theme.text : Theme.dim
                    Behavior on color { ColorAnimation { duration: 250 } }
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Quickshell.execDetached(["swaymsg", "workspace", "number", String(cell.modelData.n)])
            }
        }
    }

    WheelHandler {
        onWheel: ev => Quickshell.execDetached(["swaymsg",
            "focus output " + root.mon + "; workspace " + (ev.angleDelta.y > 0 ? "prev_on_output" : "next_on_output")])
    }
}
