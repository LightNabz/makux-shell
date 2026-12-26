import QtQuick
import QtQuick.Layouts

// Material-style segmented control
RowLayout {
    id: chips
    property var options: []
    property var value
    signal picked(var v)
    spacing: 4
    Repeater {
        model: chips.options
        Rectangle {
            required property var modelData
            readonly property bool on: chips.value === modelData.value
            Layout.fillWidth: true
            implicitWidth: text.implicitWidth + 18
            implicitHeight: 28
            radius: on ? height / 2 : Theme.radius
            color: on ? Theme.cream : Theme.raised
            Behavior on radius { NumberAnimation { duration: Theme.quick } }
            Behavior on color { ColorAnimation { duration: Theme.quick } }
            Txt { id: text; anchors.centerIn: parent; text: parent.modelData.label; font.pixelSize: 11; color: parent.on ? Theme.ink : Theme.cream }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: chips.picked(parent.modelData.value) }
        }
    }
}
