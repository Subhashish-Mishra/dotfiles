pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Per-monitor workspace + window-title state streamed from sway IPC (scripts/ws.sh)
Singleton {
    id: root
    property var state: ({})
    function ws(mon)    { return (state[mon] && state[mon].ws) ? state[mon].ws : [] }
    function title(mon) { return (state[mon] && state[mon].title) ? state[mon].title : "" }

    Process {
        running: true
        command: [Quickshell.shellDir + "/scripts/ws.sh"]
        stdout: SplitParser { onRead: data => { try { root.state = JSON.parse(data) } catch (e) {} } }
    }
}
