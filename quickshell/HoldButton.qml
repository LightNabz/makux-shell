import Quickshell.Widgets
import QtQuick

// fires only after being held; a plain click does nothing
ClippingRectangle {
    id: btn
    property string label
    property real progress: 0
    signal confirmed()
    implicitHeight: 40
    radius: height / 2
    color: Theme.raised
    border.width: area.containsMouse ? 1 : 0
    border.color: Theme.accent

    Rectangle {
        width: parent.width * btn.progress
        height: parent.height
        color: Theme.accent
    }
    Txt { anchors.centerIn: parent; text: btn.label; color: btn.progress > 0.5 ? Theme.ink : Theme.cream }
    NumberAnimation {
        id: fill
        target: btn; property: "progress"; from: 0; to: 1; duration: 1000
        onFinished: { btn.progress = 0; btn.confirmed() }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: fill.restart()
        onReleased: { fill.stop(); btn.progress = 0 }
        onCanceled: { fill.stop(); btn.progress = 0 }
    }
    onVisibleChanged: { fill.stop(); progress = 0 }
}
