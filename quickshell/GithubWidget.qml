import QtQuick

RetroWindow {
    id: root
    property int style: 0
    readonly property int weeks: style % 2 ? 17 : 53
    // columns are weeks starting Sunday, so pad the first one
    readonly property var cells: {
        const d = GitHub.days
        if (!d.length) return []
        const pad = new Date(d[0].date + "T12:00:00").getDay()
        const all = Array(pad).fill({ level: -1 }).concat(d)
        return all.slice(Math.max(0, Math.ceil(all.length / 7) - weeks) * 7)
    }
    title: (WidgetStore.github || "github").toUpperCase()

    Column {
        spacing: 10 * root.s
        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            flow: Grid.TopToBottom
            rows: 7
            spacing: 2 * root.s
            Repeater {
                model: root.cells
                Rectangle {
                    required property var modelData
                    width: 8 * root.s; height: width
                    // empty days stay dim, busy ones climb to full accent
                    color: modelData.level < 0 ? "transparent"
                         : modelData.level === 0 ? Qt.tint(Theme.container, Qt.alpha(Theme.cream, 0.07))
                         : Qt.tint(Theme.container, Qt.alpha(Theme.accent, 0.25 + modelData.level * 0.1875))
                }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8 * root.s
            Pill { s: root.s; visible: GitHub.status !== ""; text: GitHub.status }
            Pill { s: root.s; visible: GitHub.days.length > 0; text: GitHub.streak + " day streak" }
            Pill { s: root.s; visible: GitHub.total !== ""; text: GitHub.total + " this year" }
        }
    }
}
