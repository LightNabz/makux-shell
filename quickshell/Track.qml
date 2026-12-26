import QtQuick

// expressive M3 slider: thick track, thin handle
Item {
    id: track
    property real position: 0 // 0..1
    signal moved(real p)
    implicitHeight: 22
    property real shown: Math.max(0, Math.min(1, position))
    Behavior on shown { NumberAnimation { duration: Theme.quick; easing.type: Easing.OutCubic } }
    readonly property real x0: shown * (width - 4)

    Rectangle { width: Math.max(0, track.x0 - 4); height: 14; y: 4; radius: 7; color: Theme.accent }
    Rectangle { x: track.x0 + 8; width: Math.max(0, track.width - x); height: 14; y: 4; radius: 7; color: Theme.raised }
    Rectangle { x: track.x0; width: 4; height: 22; radius: 2; color: Theme.cream }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function set(x) { track.moved(Math.max(0, Math.min(1, x / width))) }
        onPressed: e => set(e.x)
        onPositionChanged: e => set(e.x)
    }
}
