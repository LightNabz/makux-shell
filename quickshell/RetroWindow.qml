import QtQuick

// old-OS window with a hard shadow, filled with accent-tinted surfaces
Item {
    id: win
    property string title
    property real s: 1
    default property alias content: holder.data
    implicitWidth: frame.width + 6 * s
    implicitHeight: frame.height + 6 * s

    Rectangle { x: 6 * win.s; y: 6 * win.s; width: frame.width; height: frame.height; radius: 6; color: Qt.rgba(0, 0, 0, 0.55) }
    Rectangle {
        id: frame
        width: Math.max(holder.childrenRect.width + 32 * win.s, 130 * win.s)
        height: holder.childrenRect.height + bar.height + 28 * win.s
        radius: 6
        color: Theme.container
        border { width: 2; color: Theme.cream }

        Rectangle {
            id: bar
            x: 2; y: 2; width: parent.width - 4; height: 24 * win.s
            topLeftRadius: 4; topRightRadius: 4
            color: Theme.accent
            Txt { x: 8 * win.s; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 60 * win.s; text: win.title; color: Theme.ink; font.bold: true; font.pixelSize: 11 * win.s }
            Row {
                anchors { right: parent.right; rightMargin: 6 * win.s; verticalCenter: parent.verticalCenter }
                spacing: 4 * win.s
                Repeater {
                    model: 3
                    Rectangle { width: 9 * win.s; height: width; color: Theme.cream; border { width: 1; color: Theme.ink } }
                }
            }
        }
        Item {
            id: holder
            anchors.horizontalCenter: parent.horizontalCenter
            y: bar.height + 14 * win.s
            width: childrenRect.width; height: childrenRect.height
        }
    }
}
