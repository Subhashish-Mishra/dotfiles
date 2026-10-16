//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

// Custom session lock screen (ext-session-lock). Launched by ~/.config/sway/scripts/lock.sh.
// Auth goes through PAM with the same stack as swaylock (/etc/pam.d/swaylock).
// On a successful unlock a marker file is written so lock.sh knows it was a clean exit; on any other exit
// lock.sh falls back to swaylock so the session can never be left locked with no unlocker.
ShellRoot {
    id: root
    readonly property string marker: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/qs-lock-unlocked"
    readonly property int testSecs: parseInt(Quickshell.env("LOCK_TEST_SECONDS") || "0")   // >0: auto-unlock (testing only)
    property string buffer: ""
    property string status: ""        // "" | "checking" | "wrong"
    property int shakes: 0

    function submit() {
        if (pam.active || buffer === "") return
        status = "checking"
        pam.start()
    }
    function typed(ev) {
        if (pam.active) return
        if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) submit()
        else if (ev.key === Qt.Key_Backspace) buffer = buffer.slice(0, -1)
        else if (ev.key === Qt.Key_Escape || (ev.key === Qt.Key_U && (ev.modifiers & Qt.ControlModifier))) buffer = ""
        else if (ev.text.length === 1 && ev.text >= " " && !(ev.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            buffer += ev.text
            if (status === "wrong") status = ""
        }
    }
    function unlock() {
        Quickshell.execDetached(["touch", marker])
        lock.locked = false
        quitTimer.start()
    }
    Timer { id: quitTimer; interval: 400; onTriggered: Qt.quit() }
    Timer { running: root.testSecs > 0; interval: root.testSecs * 1000; onTriggered: root.unlock() }

    PamContext {
        id: pam
        config: "swaylock"
        onPamMessage: { if (responseRequired) respond(root.buffer) }
        onCompleted: result => {
            if (result === PamResult.Success) root.unlock()
            else { root.status = "wrong"; root.shakes++; root.buffer = "" }
        }
        onError: { root.status = "wrong"; root.shakes++; root.buffer = "" }
    }

    WlSessionLock {
        id: lock
        locked: true
        WlSessionLockSurface {
            id: surf
            color: "#11111b"
            LockView { ctl: root; anchors.fill: parent; screenName: surf.screen ? surf.screen.name : "" }
        }
    }
}
