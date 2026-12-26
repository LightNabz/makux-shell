import Quickshell.Widgets
import QtQuick

// M3-style action card; with hold, the accent has to fill it before it fires
Item {
    id: tile
    property string icon
    property string label
    property string note
    property bool hold: false
    property real progress: 0
    signal confirmed()

    ClippingRectangle {
        anchors.fill: parent
        radius: area.pressed ? 36 : area.containsMouse ? 28 : Theme.radius + 8
        color: area.containsMouse ? Theme.raised : Theme.surface
        scale: area.pressed ? 0.97 : 1
        Behavior on radius { NumberAnimation { duration: Theme.quick; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.quick; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.quick } }

        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: parent.height * tile.progress; color: Theme.accent }
        Column {
            anchors.centerIn: parent
            spacing: 10
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: tile.icon; font.pixelSize: 34; color: tile.progress > 0.55 ? Theme.ink : Theme.accent }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: tile.label; font.pixelSize: 15; font.bold: true; color: tile.progress > 0.45 ? Theme.ink : Theme.cream }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: tile.note; font.pixelSize: 11; color: tile.progress > 0.3 ? Theme.ink : Theme.muted }
        }
    }
    NumberAnimation {
        id: fill
        target: tile; property: "progress"; to: 1; duration: 1000
        onFinished: { tile.progress = 0; tile.confirmed() }
    }
    NumberAnimation { id: drain; target: tile; property: "progress"; to: 0; duration: Theme.quick }
    function release() { if (fill.running) { fill.stop(); drain.restart() } }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: if (tile.hold) { drain.stop(); fill.restart() }
        onReleased: tile.release()
        onCanceled: tile.release()
        onClicked: if (!tile.hold) tile.confirmed()
    }
    onVisibleChanged: { fill.stop(); progress = 0 }
}
