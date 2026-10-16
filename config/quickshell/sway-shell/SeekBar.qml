import QtQuick

// Plain progress/seek bar: click or drag to seek.
Item {
    id: s
    property real value: 0
    property color accent: "#ffffff"
    property bool dragging: false
    property real dragValue: 0
    readonly property real shown: dragging ? dragValue : value
    signal seeked(real frac)
    implicitHeight: 22

    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 5; radius: 2.5; color: Qt.rgba(1, 1, 1, 0.22) }
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width * s.shown; height: 5; radius: 2.5; color: s.accent }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: parent.width * s.shown - width / 2
        width: s.dragging ? 16 : 13; height: width; radius: width / 2; color: "#fff"
        Behavior on width { NumberAnimation { duration: 100 } }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function frac(x) { return Math.min(1, Math.max(0, x / width)) }
        onPressed: ev => { s.dragging = true; s.dragValue = frac(ev.x) }
        onPositionChanged: ev => { if (pressed) s.dragValue = frac(ev.x) }
        onReleased: { s.seeked(s.dragValue); s.dragging = false }
    }
}
