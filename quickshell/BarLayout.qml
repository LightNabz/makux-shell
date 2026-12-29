import QtQuick
import QtQuick.Layouts

// pick a side for each module, arrows reorder within that side
ColumnLayout {
    id: layout
    spacing: 6
    readonly property var sides: ["barLeft", "barCenter", "barRight"]

    function sideOf(id) { return sides.find(s => Theme.prefs[s].includes(id)) ?? "" }
    function place(id, side) {
        if (sideOf(id) === side) return
        for (const s of sides) Theme.prefs[s] = [...Theme.prefs[s]].filter(x => x !== id)
        if (side) Theme.prefs[side] = [...Theme.prefs[side], id]
    }
    function shift(id, d) {
        const side = sideOf(id)
        if (!side) return
        const list = [...Theme.prefs[side]]
        const i = list.indexOf(id), j = i + d
        if (j < 0 || j >= list.length) return
        list[i] = list[j]
        list[j] = id
        Theme.prefs[side] = list
    }

    Repeater {
        model: [...Theme.prefs.stickers.map((s, i) => ({ id: s.id, label: "Sticker #" + (i + 1) })),
                { id: "audio", label: "Speaker" }, { id: "mic", label: "Mic" }, { id: "bell", label: "Bell" },
                { id: "workspaces", label: "Workspaces" }, { id: "island", label: "Island" },
                { id: "media", label: "Track title" }, { id: "tray", label: "Tray" },
                { id: "status", label: "Rec / coffee" }, { id: "network", label: "Network" }, { id: "battery", label: "Battery" },
                { id: "center", label: "Menu button" }]
        RowLayout {
            id: line
            required property var modelData
            spacing: 4
            Txt { text: line.modelData.label; font.pixelSize: 11; Layout.preferredWidth: 92 }
            Chips {
                options: [{ label: "L", value: "barLeft" }, { label: "C", value: "barCenter" },
                          { label: "R", value: "barRight" }, { label: "Off", value: "" }]
                value: layout.sideOf(line.modelData.id)
                onPicked: v => layout.place(line.modelData.id, v)
            }
            Tile { implicitWidth: 28; implicitHeight: 28; icon: "\uf053"; onClicked: layout.shift(line.modelData.id, -1) }
            Tile { implicitWidth: 28; implicitHeight: 28; icon: "\uf054"; onClicked: layout.shift(line.modelData.id, 1) }
        }
    }
}
