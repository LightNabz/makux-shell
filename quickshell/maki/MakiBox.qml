import qs
import qs.maki
import QtQuick

// portrait plus visual novel text box
Row {
    id: box
    property var message: null
    property int typed: 0
    readonly property string line: message?.text ?? ""
    spacing: 8
    onMessageChanged: typed = 0

    Timer { interval: 28; repeat: true; running: box.typed < box.line.length; onTriggered: box.typed++ }
    // small talk leaves on its own; reminders wait for you
    Timer {
        interval: 30000
        running: box.message !== null && !box.message.reminder && !hover.hovered
        onTriggered: Maki.dismiss()
    }
    HoverHandler { id: hover }

    AnimatedImage {
        anchors.bottom: parent.bottom
        width: 165; height: 185
        fillMode: Image.PreserveAspectFit
        source: !box.message ? "" : box.message.image ? "file://" + box.message.image : Maki.image(box.message.mood)
        mipmap: true
    }
    RetroWindow {
        anchors.bottom: parent.bottom
        title: Maki.name.toUpperCase()
        Column {
            spacing: 10
            Item {
                width: 300
                height: Math.max(44, full.implicitHeight)
                Txt { id: full; visible: false; width: parent.width; wrapMode: Text.Wrap; text: box.line }
                Txt { width: parent.width; wrapMode: Text.Wrap; elide: Text.ElideNone; text: box.line.slice(0, box.typed) }
                MouseArea { anchors.fill: parent; onClicked: box.typed = box.line.length }
            }
            Row {
                anchors.right: parent.right
                spacing: 8
                Tile { implicitWidth: 110; implicitHeight: 30; iconSize: 12; icon: "Snooze 10m"; onClicked: Maki.snooze() }
                Tile { implicitWidth: 64; implicitHeight: 30; iconSize: 12; icon: "OK"; active: true; onClicked: Maki.dismiss() }
            }
        }
    }
}
