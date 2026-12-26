import QtQuick
import QtQuick.Layouts

Rectangle {
    id: card
    property string title
    default property alias content: body.data
    Layout.fillWidth: true
    implicitHeight: body.implicitHeight + 24
    radius: Theme.radius + 8
    color: Theme.surface
    ColumnLayout {
        id: body
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        spacing: 10
        Txt { visible: card.title !== ""; text: card.title; color: Theme.accent; font.pixelSize: 11; font.bold: true }
    }
}
