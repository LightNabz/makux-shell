import QtQuick
import QtQuick.Layouts

RowLayout {
    id: row
    property string label
    property var node
    readonly property real level: node?.audio?.volume ?? 0
    spacing: 10
    Txt { text: row.label; Layout.preferredWidth: 70 }
    Track {
        Layout.fillWidth: true
        position: row.level
        onMoved: p => { if (row.node?.audio) row.node.audio.volume = p }
    }
    Txt { text: Math.round(row.level * 100) + "%"; Layout.preferredWidth: 36; horizontalAlignment: Text.AlignRight; color: Theme.muted }
}
