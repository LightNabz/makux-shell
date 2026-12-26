import QtQuick
import QtQuick.Layouts

Rectangle {
    id: field
    property string key
    property string hint
    Layout.fillWidth: true
    implicitHeight: 32
    radius: Theme.radius
    color: Theme.raised
    border.width: input.activeFocus ? 1 : 0
    border.color: Theme.accent
    TextInput {
        id: input
        anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
        verticalAlignment: Text.AlignVCenter
        clip: true
        maximumLength: 40
        color: Theme.cream
        font.family: Theme.font
        font.pixelSize: 13
        text: Theme.prefs[field.key]
        onTextEdited: Theme.prefs[field.key] = text
        Txt { anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: field.hint; color: Theme.muted }
    }
}
