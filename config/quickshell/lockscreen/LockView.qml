import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris

// One lock surface (one per monitor): blurred wallpaper, clock, password field.
Item {
    id: view
    property var ctl
    property string screenName: ""
    readonly property string home: Quickshell.env("HOME")
    readonly property color accent: ({ "DP-1": "#d0a8ff", "DP-2": "#62b6ff", "HDMI-A-1": "#4dffa0" })[screenName] || "#d0a8ff"
    readonly property string font: "FiraCode Nerd Font Mono"
    readonly property string user: Quickshell.env("USER")
    readonly property bool wrong: ctl.status === "wrong"
    focus: true
    Keys.onPressed: ev => ctl.typed(ev)
    Component.onCompleted: forceActiveFocus()

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // ---- background
    Rectangle { anchors.fill: parent; color: "#11111b" }
    Image {
        id: bgImg
        anchors.fill: parent
        source: view.screenName === "" ? "" : "file://" + view.home + "/.config/sway/wallpaper-" + view.screenName + ".png"
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 1920; sourceSize.height: 1080
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: bgImg
        visible: bgImg.status === Image.Ready
        autoPaddingEnabled: false
        blurEnabled: true; blur: 1.0; blurMax: 64
        brightness: -0.38; saturation: -0.1
    }
    Rectangle { anchors.fill: parent; color: Qt.rgba(0.04, 0.04, 0.08, 0.30) }

    // ---- clock
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.17
        spacing: 4
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm AP").split(" ")[0]
            color: "#ffffff"; font.family: view.font; font.pixelSize: Math.min(150, view.height * 0.16); font.bold: true
            renderType: Text.NativeRendering
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "AP")
            color: view.accent; font.family: view.font; font.pixelSize: 30; font.bold: true
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
            color: "#cdd6f4"; font.family: view.font; font.pixelSize: 22
        }
    }

    // ---- avatar + password field
    Column {
        id: login
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.56
        spacing: 18
        property real shakeX: 0
        transform: Translate { x: login.shakeX }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 84; height: 84; radius: 42
            color: Qt.rgba(1, 1, 1, 0.10)
            border.width: 3; border.color: view.wrong ? "#f38ba8" : view.accent
            Behavior on border.color { ColorAnimation { duration: 200 } }
            Text { anchors.centerIn: parent; text: view.user.charAt(0).toUpperCase(); color: "#ffffff"; font.family: view.font; font.pixelSize: 38; font.bold: true }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: view.user; color: "#cdd6f4"; font.family: view.font; font.pixelSize: 18 }

        Rectangle {
            id: field
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340; height: 56; radius: 28
            color: Qt.rgba(0.07, 0.07, 0.11, 0.72)
            border.width: 2; border.color: view.wrong ? "#f38ba8" : (ctl.buffer.length > 0 ? view.accent : Qt.rgba(1, 1, 1, 0.25))
            Behavior on border.color { ColorAnimation { duration: 180 } }
            Text {
                anchors.centerIn: parent
                visible: ctl.buffer.length === 0
                text: ctl.status === "checking" ? "Checking…" : "Password"
                color: "#7f849c"; font.family: view.font; font.pixelSize: 16
            }
            Row {
                anchors.centerIn: parent
                spacing: 8
                Repeater {
                    model: Math.min(ctl.buffer.length, 18)
                    Rectangle {
                        width: 12; height: 12; radius: 6; color: view.accent
                        scale: 0
                        Component.onCompleted: scale = 1
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }
                    }
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 20
            text: view.wrong ? "Wrong password" : ""
            color: "#f38ba8"; font.family: view.font; font.pixelSize: 15
        }
    }
    SequentialAnimation {
        id: shake
        NumberAnimation { target: login; property: "shakeX"; to: -18; duration: 50 }
        NumberAnimation { target: login; property: "shakeX"; to: 18; duration: 80 }
        NumberAnimation { target: login; property: "shakeX"; to: -12; duration: 70 }
        NumberAnimation { target: login; property: "shakeX"; to: 12; duration: 70 }
        NumberAnimation { target: login; property: "shakeX"; to: 0; duration: 50 }
    }
    Connections { target: ctl; function onShakesChanged() { shake.restart() } }

    // ---- now playing
    readonly property var player: {
        const ps = Mpris.players.values
        for (let i = 0; i < ps.length; i++) if (ps[i].isPlaying) return ps[i]
        return null
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 36
        visible: view.player !== null
        width: Math.min(parent.width - 80, 700); horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
        text: view.player ? ("󰎇  " + view.player.trackTitle + (view.player.trackArtist ? "  —  " + view.player.trackArtist : "")) : ""
        color: view.accent; font.family: view.font; font.pixelSize: 16
    }
}
