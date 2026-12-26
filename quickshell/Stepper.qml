import QtQuick
import QtQuick.Layouts

RowLayout {
    id: row
    property string label
    property string key
    property int min
    property int max
    property int step
    spacing: 10
    Txt { text: row.label; Layout.preferredWidth: 110 }
    Track {
        Layout.fillWidth: true
        position: (Theme.prefs[row.key] - row.min) / (row.max - row.min)
        onMoved: p => Theme.prefs[row.key] = row.min + Math.round(p * (row.max - row.min) / row.step) * row.step
    }
    Txt { text: Theme.prefs[row.key]; Layout.preferredWidth: 30; horizontalAlignment: Text.AlignRight; color: Theme.muted }
}
