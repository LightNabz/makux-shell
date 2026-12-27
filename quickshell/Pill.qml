import QtQuick

Rectangle {
    property alias text: label.text
    property real s: 1
    width: label.implicitWidth + 20 * s
    height: 24 * s
    radius: height / 2
    color: Theme.containerHigh
    Txt { id: label; anchors.centerIn: parent; font.pixelSize: 12 * parent.s; font.bold: true }
}
