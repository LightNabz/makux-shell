import QtQuick

// the "add widget" window; drag it by any empty spot if it's in the way
RetroWindow {
    id: dock
    property bool picking: false
    signal picked(string type)
    signal done()
    title: "ADD WIDGET"

    Item {
        width: buttons.width
        height: buttons.height + 22
        MouseArea { anchors.fill: parent; drag.target: dock; cursorShape: Qt.OpenHandCursor }
        Row {
            id: buttons
            spacing: 8
            Repeater {
                model: [{ type: "clock", icon: "\uf017", label: "Clock" }, { type: "weather", icon: "\uf0c2", label: "Weather" },
                        { type: "sticker", icon: "\uf03e", label: "Sticker" }, { type: "github", icon: "\uf09b", label: "GitHub" },
                        { type: "system", icon: "\uf2db", label: "System" }, { type: "note", icon: "\uf249", label: "Note" },
                        { type: "cassette", icon: "\uf001", label: "Cassette" }, { type: "pomodoro", icon: "\uf017", label: "Pomodoro" },
                        { type: "done", icon: "\uf00c", label: "Done" }]
                Rectangle {
                    id: button
                    required property var modelData
                    readonly property bool lit: area.containsMouse || (dock.picking && modelData.type === "sticker")
                    readonly property bool primary: modelData.type === "done"
                    width: 66; height: 58
                    radius: 12
                    color: primary ? Theme.cream : lit ? Theme.containerHigh : Theme.bg
                    border { width: primary && lit ? 2 : 0; color: Theme.accent }
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: button.modelData.icon; font.pixelSize: 17; color: button.primary ? Theme.ink : Theme.accent }
                        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: button.modelData.label; font.pixelSize: 10; color: button.primary ? Theme.ink : Theme.cream }
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: button.primary ? dock.done() : dock.picked(button.modelData.type)
                    }
                }
            }
        }
        Txt {
            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
            text: "Click to select  ·  drag to move  ·  scroll to resize  ·  Esc to finish"
            color: Theme.muted; font.pixelSize: 11
        }
    }
}
