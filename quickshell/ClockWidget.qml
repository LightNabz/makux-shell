import Quickshell
import QtQuick

RetroWindow {
    id: root
    title: "CLOCK"
    readonly property string time: Qt.formatDateTime(clock.date, Theme.timeFormat).replace(/\s*[AP]M$/i, "")
    readonly property string date: Qt.formatDateTime(clock.date, "ddd, d MMM").toUpperCase()

    Column {
        spacing: 12 * root.s
        SystemClock { id: clock; precision: SystemClock.Minutes }
        PixelNumber { anchors.horizontalCenter: parent.horizontalCenter; text: root.time; shadow: root.bare; px: Math.max(2, Math.round((root.bare ? 14 : 11) * root.s)) }
        Pill { anchors.horizontalCenter: parent.horizontalCenter; text: root.date; s: root.s }
    }
}
