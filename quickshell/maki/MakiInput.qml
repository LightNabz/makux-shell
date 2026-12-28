import qs
import qs.maki
import QtQuick

// boxed text input that reports every edit; set the text with load()
Rectangle {
    id: box
    property bool multiline: false
    property string hint
    signal edited(string text)
    function load(value) { area.text = value }

    height: multiline ? 92 : 30
    radius: Theme.radius
    color: Theme.raised
    border { width: area.activeFocus ? 1 : 0; color: Theme.accent }
    clip: true

    Flickable {
        id: flick
        anchors { fill: parent; margins: 7 }
        contentHeight: area.height
        clip: true
        TextEdit {
            id: area
            width: flick.width
            height: Math.max(flick.height, contentHeight)
            color: Theme.cream
            font { family: Theme.font; pixelSize: 12 }
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            Keys.onReturnPressed: e => e.accepted = !box.multiline
            onTextChanged: if (activeFocus) box.edited(text)
            onCursorRectangleChanged: {
                const r = cursorRectangle
                if (r.y < flick.contentY) flick.contentY = r.y
                else if (r.y + r.height > flick.contentY + flick.height) flick.contentY = r.y + r.height - flick.height
            }
        }
    }
    Txt { x: 7; y: 7; visible: area.text === ""; text: box.hint; color: Theme.muted; font.pixelSize: 12 }
}
