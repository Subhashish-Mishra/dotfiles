import QtQuick
import Quickshell

// Bar media pill: play/pause state icon + title, background fills with track progress.
// Click -> popup card. Right-click play/pause, middle next, scroll seeks.
Item {
    id: root
    required property color accent
    required property bool isMain               // the DP-1 instance positions the popup
    readonly property var p: Media.active
    implicitHeight: 34
    implicitWidth: pill.width

    Rectangle {
        id: pill
        anchors.right: parent.right
        width: 320; height: 34; radius: 12
        color: Theme.pill
        clip: true
        opacity: (root.isMain && Media.popupOpen) ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 160 } }

        Item {   // progress fill: a full-size rounded rect cropped to the progress width, so it always follows the pill's corners
            height: parent.height
            width: parent.width * Media.progress
            clip: true
            Behavior on width { NumberAnimation { duration: 300 } }
            Rectangle {
                width: pill.width; height: pill.height; radius: pill.radius
                color: Qt.alpha(root.accent, 0.38)
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 10
            Txt {   // playback state
                anchors.verticalCenter: parent.verticalCenter
                text: Media.playing ? "󰐊" : "󰏤"
                color: root.accent
                font.pixelSize: 16
            }
            Txt {
                width: 220
                elide: Text.ElideRight
                text: root.p ? (root.p.trackTitle || root.p.identity) : "nothing playing"
                color: !root.p ? Theme.dim : (Media.playing ? "#ffffff" : Theme.subtext)
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Connections { target: Media; function onPopupOpenChanged() { if (Media.popupOpen) pill.pos() } }
        function pos() { if (root.isMain) Media.anchorRight = pill.mapToItem(null, pill.width, 0).x }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor
            onClicked: ev => {
                if (ev.button === Qt.RightButton) { if (root.p) root.p.togglePlaying() }
                else if (ev.button === Qt.MiddleButton) { if (root.p) root.p.next() }
                else Media.popupOpen = !Media.popupOpen
            }
            onWheel: ev => { if (root.p && root.p.canSeek) root.p.position = Math.max(0, root.p.position + (ev.angleDelta.y > 0 ? 5 : -5)) }
        }
    }
}
