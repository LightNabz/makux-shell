import QtQuick

// tape spool: "fill" is how much tape is wound on it
Item {
    id: reel
    property real fill: 0.5
    property real s: 1
    property bool spinning: false
    width: 58 * s; height: width

    Rectangle { anchors.centerIn: parent; width: (30 + 28 * reel.fill) * reel.s; height: width; radius: width / 2; color: "#3a2a1c" }
    Rectangle {
        id: hub
        anchors.centerIn: parent
        width: 28 * reel.s; height: width; radius: width / 2
        color: Theme.cream
        Repeater {
            model: 3
            Rectangle {
                required property int index
                anchors.centerIn: parent
                width: parent.width - 4 * reel.s; height: 4 * reel.s
                rotation: index * 60
                color: Theme.ink
            }
        }
        Rectangle { anchors.centerIn: parent; width: 10 * reel.s; height: width; radius: width / 2; color: Theme.cream }
        RotationAnimator on rotation { from: 0; to: 360; duration: 2400; loops: Animation.Infinite; running: true; paused: !reel.spinning }
    }
}
