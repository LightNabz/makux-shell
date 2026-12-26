import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: history
    // same fade and rise as Page
    transform: Translate { id: shift }
    onVisibleChanged: if (visible) enter.restart()
    ParallelAnimation {
        id: enter
        NumberAnimation { target: history; property: "opacity"; from: 0; to: 1; duration: Theme.slow }
        NumberAnimation { target: shift; property: "y"; from: 18; to: 0; duration: Theme.slow; easing.type: Easing.OutCubic }
    }
    spacing: 10

    RowLayout {
        spacing: 8
        Txt { text: Theme.prefs.dnd ? "Do not disturb is on" : History.items.length + " saved"; color: Theme.muted; Layout.fillWidth: true }
        Tile { implicitWidth: 40; implicitHeight: 30; icon: "\uf1f6"; active: Theme.prefs.dnd; onClicked: Theme.prefs.dnd = !Theme.prefs.dnd }
        Tile { implicitWidth: 40; implicitHeight: 30; icon: "\uf1f8"; onClicked: History.clear() }
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 8
        model: History.items
        delegate: Rectangle {
            id: card
            required property var modelData
            width: list.width
            height: content.height + 20
            radius: Theme.radius + 2
            color: Theme.surface
            Column {
                id: content
                x: 12; y: 10
                width: parent.width - 48
                spacing: 3
                Txt {
                    width: parent.width
                    text: (card.modelData.app || "App") + "  ·  " + Qt.formatDateTime(card.modelData.time, Theme.timeFormat)
                    color: Theme.accent; font.pixelSize: 11
                }
                Txt { width: parent.width; text: card.modelData.summary; font.bold: true }
                Txt {
                    width: parent.width
                    visible: text !== ""
                    text: card.modelData.body
                    color: Theme.muted
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                }
            }
            Txt {
                anchors { right: parent.right; top: parent.top; margins: 10 }
                text: "\uf00d"; color: Theme.muted
                MouseArea { anchors.fill: parent; anchors.margins: -8; onClicked: History.remove(card.modelData.id) }
            }
        }
        Txt { anchors.centerIn: parent; visible: list.count === 0; text: "You’re all caught up"; color: Theme.muted }
    }
}
