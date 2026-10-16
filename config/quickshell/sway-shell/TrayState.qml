pragma Singleton
import QtQuick

// State for the custom tray menu (see TrayMenu.qml): which tray item's menu is open and where.
QtObject {
    property var item: null            // SystemTrayItem
    property string screenName: "DP-1"
    property real anchorX: 0           // screen x of the clicked icon's centre
    property var stack: []             // opened submenu entries (breadcrumb)
    readonly property bool open: item !== null
    readonly property var current: stack.length ? stack[stack.length - 1] : (item ? item.menu : null)
    function openFor(it, x, scr) { stack = []; anchorX = x; screenName = scr || "DP-1"; item = it }
    function push(entry) { stack = stack.concat([entry]) }
    function back() { stack = stack.slice(0, -1) }
    function close() {  item = null; stack = [] }
}
