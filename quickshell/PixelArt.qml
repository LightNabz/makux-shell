import QtQuick

// bitmap drawn with squares: stays razor sharp and takes any color
Item {
    id: art
    property var rows: []
    property int px: 6
    property color color: Theme.cream
    property bool shadow: false
    implicitWidth: (rows[0]?.length ?? 0) * px + (shadow ? px : 0)
    implicitHeight: rows.length * px + (shadow ? px : 0)

    readonly property var cells: {
        const lit = []
        rows.forEach((r, y) => { for (let x = 0; x < r.length; x++) if (r[x] === "#") lit.push({ x: x, y: y }) })
        return lit
    }

    Repeater {
        model: art.shadow ? art.cells : []
        Rectangle { required property var modelData; x: (modelData.x + 0.5) * art.px; y: (modelData.y + 0.5) * art.px; width: art.px; height: art.px; color: Theme.bg }
    }
    Repeater {
        model: art.cells
        Rectangle { required property var modelData; x: modelData.x * art.px; y: modelData.y * art.px; width: art.px; height: art.px; color: art.color }
    }
}
