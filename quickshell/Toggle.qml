import QtQuick
import QtQuick.Layouts

RowLayout {
    id: row
    property string label
    property string key
    Txt { text: row.label; Layout.fillWidth: true }
    Rectangle {
        readonly property bool on: Theme.prefs[row.key]
        implicitWidth: 44
        implicitHeight: 24
        radius: 12
        color: on ? Theme.accent : Theme.raised
        Rectangle {
            x: parent.on ? 23 : 3
            y: 3; width: 18; height: 18; radius: 9
            color: parent.on ? Theme.ink : Theme.muted
            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Theme.prefs[row.key] = !parent.on }
    }
}
