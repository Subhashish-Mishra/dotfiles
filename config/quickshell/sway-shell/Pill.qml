import QtQuick

// Rounded translucent container that sizes itself to its contents.
// Set clickable: true and handle onClicked / onWheeled for mouse interaction.
Rectangle {
    id: pill
    default property alias content: row.data
    property int pad: 12
    property alias spacing: row.spacing
    property alias hovered: hover.hovered
    property bool clickable: false
    signal clicked(var ev)
    signal wheeled(var ev)
    implicitWidth: row.implicitWidth + pad * 2
    implicitHeight: 34
    radius: 12
    color: Theme.pill
    Row { id: row; anchors.centerIn: parent; spacing: 0 }
    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: pill.clickable ? (Qt.LeftButton | Qt.RightButton | Qt.MiddleButton) : Qt.NoButton
        cursorShape: pill.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: ev => pill.clicked(ev)
        onWheel: ev => pill.wheeled(ev)
    }
}
