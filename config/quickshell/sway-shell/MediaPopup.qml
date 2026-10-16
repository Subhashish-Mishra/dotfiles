import QtQuick
import Quickshell
import Quickshell.Wayland

// Popup (DP-1) hosting the media card.
Scope {
    id: root
    property bool shown: Media.popupOpen
    property real t: shown ? 1 : 0          // pill -> card morph progress
    Behavior on t { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
    readonly property real edgeR: Media.anchorRight + 10     // screen x of the pill's right edge
    readonly property real winLeft: Math.max(10, edgeR - 460)
    readonly property var dp1: {
        const ss = Quickshell.screens
        for (let i = 0; i < ss.length; i++) if (ss[i].name === "DP-1") return ss[i]
        return null
    }

    // click-away layer, below the popup
    PanelWindow {
        visible: root.shown
        screen: root.dp1
        anchors { top: true; bottom: true; left: true; right: true }
        margins.top: 46
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-catcher"
        WlrLayershell.layer: WlrLayer.Top
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: Media.popupOpen = false }
    }

    PanelWindow {
        id: win
        visible: root.shown || root.t > 0.005
        screen: root.dp1
        anchors { top: true; left: true }
        margins.top: 0
        // fixed-size surface (resizing it leaves blur artifacts); the card is right-aligned inside
        margins.left: root.winLeft
        implicitWidth: 460
        implicitHeight: 560
        mask: Region { item: wrap }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-popup"
        WlrLayershell.layer: WlrLayer.Overlay

        Item {
            id: wrap
            x: root.edgeR - root.winLeft - width
            y: 6                                  // same top as the bar pill
            width: card.width
            height: card.height
            MediaCard { id: card; t: root.t }
        }
    }
}
