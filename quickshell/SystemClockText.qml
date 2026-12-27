import Quickshell
import QtQuick

Column {
    id: clockText
    property real size: 1
    property bool outlined: false
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, Theme.timeFormat)
        font.pixelSize: 84 * clockText.size
        font.bold: true
        style: clockText.outlined ? Text.Outline : Text.Normal
        styleColor: Theme.bg
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
        color: Theme.accent
        font.pixelSize: 18 * clockText.size
        style: clockText.outlined ? Text.Outline : Text.Normal
        styleColor: Theme.bg
    }
}
