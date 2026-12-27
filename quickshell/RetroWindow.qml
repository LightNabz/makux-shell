import QtQuick

// frame around a widget. kind: "window" (old OS), "card" (soft, no title bar), "none"
Item {
    id: win
    property string title
    property real s: 1
    property string kind: "window"
    readonly property bool os: kind === "window"
    readonly property bool bare: kind === "none"
    default property alias content: holder.data
    implicitWidth: frame.width + (os ? 6 * s : 0)
    implicitHeight: frame.height + (os ? 6 * s : 0)

    Rectangle { visible: win.os; x: 6 * win.s; y: 6 * win.s; width: frame.width; height: frame.height; radius: 6; color: Qt.rgba(0, 0, 0, 0.55) }
    Rectangle {
        id: frame
        width: win.bare ? holder.width : Math.max(holder.width + 32 * win.s, 130 * win.s)
        height: win.bare ? holder.height : holder.height + bar.height + 28 * win.s
        radius: win.os ? 6 : 18 * win.s
        color: win.bare ? "transparent" : Theme.container
        border { width: win.os ? 2 : 0; color: Theme.cream }

        Rectangle {
            id: bar
            visible: win.os
            x: 2; y: 2; width: parent.width - 4; height: win.os ? 24 * win.s : 0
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
            y: win.bare ? 0 : bar.height + 14 * win.s
            width: childrenRect.width; height: childrenRect.height
        }
    }
}
