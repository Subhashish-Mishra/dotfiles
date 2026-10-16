import QtQuick
import Quickshell.Io

// Runs a command every `interval` ms and exposes its trimmed stdout as `text`.
Item {
    id: root
    property var command: []
    property int interval: 5000
    property string text: ""
    Process {
        id: proc
        command: root.command
        stdout: StdioCollector { onStreamFinished: root.text = this.text.trim() }
    }
    Timer { interval: root.interval; repeat: true; running: true; triggeredOnStart: true; onTriggered: proc.running = true }
}
