import Quickshell
import QtQuick
import QtQuick.Layouts

Card {
    id: card
    property bool live: false
    title: "STICKERS"

    function add(path) {
        const id = "sticker:" + Date.now()
        Theme.prefs.stickers = [...Theme.prefs.stickers, { id: id, file: path, mode: "music" }]
        const right = [...Theme.prefs.barRight]
        const at = right.indexOf("center")
        right.splice(at < 0 ? right.length : at, 0, id)
        Theme.prefs.barRight = right
    }
    function drop(id) {
        for (const side of ["barLeft", "barCenter", "barRight"])
            Theme.prefs[side] = [...Theme.prefs[side]].filter(x => x !== id)
        Theme.prefs.stickers = [...Theme.prefs.stickers].filter(s => s.id !== id)
    }
    function setMode(id, mode) {
        Theme.prefs.stickers = [...Theme.prefs.stickers].map(s => s.id === id ? { id: s.id, file: s.file, mode: mode } : s)
    }

    ImageGrid {
        Layout.fillHeight: false; Layout.preferredHeight: 90
        dir: Quickshell.env("HOME") + "/Pictures/Stickers"
        gifs: true
        live: card.live
        onPicked: path => card.add(path)
    }
    Repeater {
        model: Theme.prefs.stickers
        RowLayout {
            id: line
            required property var modelData
            required property int index
            spacing: 6
            Image { Layout.preferredWidth: 28; Layout.preferredHeight: 28; source: "file://" + line.modelData.file; mipmap: true; fillMode: Image.PreserveAspectFit }
            Txt { text: "#" + (line.index + 1); color: Theme.muted }
            Chips {
                Layout.fillWidth: true
                options: [{ label: "Always", value: "always" }, { label: "Music", value: "music" }, { label: "CPU", value: "cpu" }]
                value: line.modelData.mode
                onPicked: v => card.setMode(line.modelData.id, v)
            }
            Tile { implicitWidth: 28; implicitHeight: 28; icon: "\uf00d"; onClicked: card.drop(line.modelData.id) }
        }
    }
}
