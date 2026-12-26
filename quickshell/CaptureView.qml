import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: view
    // same fade and rise as Page
    transform: Translate { id: shift }
    onVisibleChanged: if (visible) enter.restart()
    ParallelAnimation {
        id: enter
        NumberAnimation { target: view; property: "opacity"; from: 0; to: 1; duration: Theme.slow }
        NumberAnimation { target: shift; property: "y"; from: 18; to: 0; duration: Theme.slow; easing.type: Easing.OutCubic }
    }
    signal done() // close the menu before capturing
    spacing: 10

    component Action: Rectangle {
        property string icon
        property string label
        signal clicked()
        Layout.fillWidth: true
        implicitHeight: 48
        radius: Theme.radius + 2
        color: area.containsMouse ? Theme.raised : Theme.surface
        Txt { x: 16; anchors.verticalCenter: parent.verticalCenter; text: parent.icon; color: Theme.accent; font.pixelSize: 16 }
        Txt { x: 48; anchors.verticalCenter: parent.verticalCenter; text: parent.label }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: parent.clicked() }
    }

    Action { icon: "\uf125"; label: "Screenshot a region"; onClicked: { view.done(); Capture.shot(false) } }
    Action { icon: "\uf108"; label: "Screenshot the screen"; onClicked: { view.done(); Capture.shot(true) } }
    Action {
        visible: !Capture.recording
        icon: "\uf03d"; label: "Record a region"
        onClicked: { view.done(); Capture.record(false) }
    }
    Action {
        icon: Capture.recording ? "\uf04d" : "\uf111"
        label: Capture.recording ? "Stop recording  " + Capture.clock : "Record the screen"
        onClicked: { if (!Capture.recording) view.done(); Capture.record(true) }
    }
    Toggle { label: "Record system sound"; key: "recordAudio" }
    Item { Layout.fillHeight: true }
}
