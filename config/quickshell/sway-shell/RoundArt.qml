import QtQuick
import QtQuick.Effects

// Album art with rounded corners (optionally blurred, for backgrounds).
Item {
    id: root
    property real radius: 14
    property bool blurred: false
    readonly property string url: Media.active ? Media.active.trackArtUrl : ""
    Rectangle { anchors.fill: parent; radius: root.radius; color: Qt.rgba(1, 1, 1, 0.08)
        Text { anchors.centerIn: parent; text: "󰎇"; font.family: Theme.font; font.pixelSize: Math.min(root.width, root.height) * 0.4; color: Qt.rgba(1, 1, 1, 0.3); visible: art.status !== Image.Ready } }
    Image { id: art; anchors.fill: parent; source: root.url; fillMode: Image.PreserveAspectCrop; visible: false; asynchronous: true; sourceSize.width: 400; sourceSize.height: 400 }
    MultiEffect {
        anchors.fill: parent
        source: art
        visible: art.status === Image.Ready
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: mask
        blurEnabled: root.blurred
        blur: 1.0
        blurMax: 64
        brightness: root.blurred ? -0.25 : 0
        saturation: root.blurred ? 0.3 : 0
    }
    Rectangle { id: mask; anchors.fill: parent; radius: root.radius; layer.enabled: true; visible: false }
}
