import Quickshell
import QtQuick

Loader {
    id: root
    property real s: 1
    property int style: 0
    readonly property string time: Qt.formatDateTime(clock.date, Theme.timeFormat).replace(/\s*[AP]M$/i, "")
    readonly property string date: Qt.formatDateTime(clock.date, "ddd, d MMM").toUpperCase()
    SystemClock { id: clock; precision: SystemClock.Minutes }
    sourceComponent: style % 2 ? bare : framed

    Component {
        id: framed
        RetroWindow {
            title: "CLOCK"; s: root.s
            Column {
                spacing: 12 * root.s
                PixelNumber { anchors.horizontalCenter: parent.horizontalCenter; text: root.time; px: Math.max(2, Math.round(11 * root.s)) }
                Pill { anchors.horizontalCenter: parent.horizontalCenter; text: root.date; s: root.s }
            }
        }
    }
    Component {
        id: bare
        Column {
            spacing: 10 * root.s
            PixelNumber { anchors.horizontalCenter: parent.horizontalCenter; text: root.time; shadow: true; px: Math.max(2, Math.round(14 * root.s)) }
            Pill { anchors.horizontalCenter: parent.horizontalCenter; text: root.date; s: root.s }
        }
    }
}
