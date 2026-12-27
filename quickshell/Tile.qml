import QtQuick

Rectangle {
    id: tile
    property string icon
    property real iconSize: 18
    property bool active: false
    signal clicked()

    implicitWidth: 71
    implicitHeight: 58
    radius: area.pressed || active ? height / 2.6 : Theme.radius + 2
    scale: area.pressed ? 0.93 : 1
    Behavior on radius { NumberAnimation { duration: Theme.quick; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: Theme.quick; easing.type: Easing.OutBack } }
    Behavior on color { ColorAnimation { duration: Theme.quick } }
    color: active ? Theme.cream : Theme.raised
    border.width: area.containsMouse ? 1 : 0
    border.color: Theme.accent

    Txt {
        anchors.centerIn: parent
        text: tile.icon
        font.pixelSize: tile.iconSize
        color: tile.active ? Theme.ink : Theme.cream
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.clicked()
    }
}
