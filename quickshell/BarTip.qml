import Quickshell
import QtQuick

// small info card for bar icons: hover to peek, click to pin, click the card to close
PopupWindow {
    id: tip
    property var rows: []
    signal closed()
    implicitWidth: card.width
    implicitHeight: card.height
    color: "transparent"

    Rectangle {
        id: card
        width: column.width + 24
        height: column.height + 18
        radius: Theme.radius + 4
        color: Theme.bg
        border { width: 2; color: Theme.raised }
        MouseArea { anchors.fill: parent; onClicked: tip.closed() }
        Column {
            id: column
            anchors.centerIn: parent
            spacing: 4
            Repeater {
                model: tip.rows
                Txt {
                    required property string modelData
                    required property int index
                    text: modelData
                    font.pixelSize: 12
                    font.bold: index === 0
                    color: index === 0 ? Theme.accent : Theme.cream
                }
            }
        }
    }
}
