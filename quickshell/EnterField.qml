import QtQuick

// pill shaped one line input, saves on Enter
Rectangle {
    id: field
    property string value
    property string hint
    signal saved(string text)
    function grab() { input.forceActiveFocus(); input.selectAll() }
    width: 280; height: 34; radius: 17
    border { width: 2; color: Theme.cream }
    color: Theme.raised
    TextInput {
        id: input
        anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: Theme.cream
        font { family: Theme.font; pixelSize: 13 }
        onAccepted: field.saved(text)
        Binding on text { value: field.value }
        Txt { anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: field.hint; color: Theme.muted }
    }
}
