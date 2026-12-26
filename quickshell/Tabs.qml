import QtQuick
import QtQuick.Layouts

// navigation bar with a pill that glides between tabs
Rectangle {
    id: tabs
    property var options: []
    property var value
    signal picked(var v)
    readonly property real cell: (width - 8) / options.length
    Layout.fillWidth: true
    implicitHeight: 52
    radius: 26
    color: Theme.surface
    Rectangle {
        x: 4 + tabs.cell * Math.max(0, tabs.options.findIndex(o => o.value === tabs.value))
        y: 4; width: tabs.cell; height: 44; radius: 22
        color: Theme.cream
        Behavior on x { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
    }
    Row {
        x: 4; y: 4
        Repeater {
            model: tabs.options
            Item {
                required property var modelData
                readonly property color tone: tabs.value === modelData.value ? Theme.ink : Theme.muted
                width: tabs.cell; height: 44
                Column {
                    anchors.centerIn: parent
                    spacing: 2
                    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.icon; color: tone; font.pixelSize: 15 }
                    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; color: tone; font.pixelSize: 10 }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: tabs.picked(parent.modelData.value) }
            }
        }
    }
}
