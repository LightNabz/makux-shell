import QtQuick

RetroWindow {
    id: root
    property int style: 0
    property string note
    property bool writing: false
    signal saved(string text)
    title: "NOTE"

    function save() { if (edit.text !== note) saved(edit.text) }
    onWritingChanged: if (writing) edit.forceActiveFocus(); else { edit.focus = false; save() }

    Rectangle { // style 1 is a paper note
        width: 220 * root.s
        height: Math.max(110 * root.s, edit.contentHeight + 20 * root.s)
        radius: Theme.radius
        color: root.style % 2 ? Theme.cream : Theme.containerHigh
        TextEdit {
            id: edit
            anchors { fill: parent; margins: 10 * root.s }
            readOnly: !root.writing
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.PlainText
            color: root.style % 2 ? Theme.ink : Theme.cream
            font { family: Theme.font; pixelSize: 13 * root.s }
            Component.onCompleted: text = root.note
            onTextChanged: if (root.writing) later.restart()
        }
        Txt {
            x: 10 * root.s; y: 10 * root.s
            visible: edit.text === "" && !root.writing
            text: "Edit mode, then the pencil"
            color: edit.color; opacity: 0.5; font.pixelSize: 11 * root.s
        }
    }
    Timer { id: later; interval: 500; onTriggered: root.save() }
}
