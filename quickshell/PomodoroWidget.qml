import QtQuick

Loader {
    id: root
    property real s: 1
    property int style: 0
    readonly property string time: String(Math.floor(Pomodoro.left / 60)).padStart(2, "0") + ":" + String(Pomodoro.left % 60).padStart(2, "0")
    sourceComponent: style % 2 ? bare : framed

    Component {
        id: framed
        RetroWindow { title: "POMODORO"; s: root.s; Loader { sourceComponent: bare } }
    }
    Component {
        id: bare
        Column {
            spacing: 10 * root.s
            Pill { anchors.horizontalCenter: parent.horizontalCenter; s: root.s; text: ({ focus: "FOCUS", break: "BREAK", long: "LONG BREAK" })[Pomodoro.phase] }
            PixelNumber { anchors.horizontalCenter: parent.horizontalCenter; text: root.time; shadow: root.style % 2 === 1; px: Math.max(2, Math.round(9 * root.s)) }
            Row { // progress blocks
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 2 * root.s
                Repeater {
                    model: 20
                    Rectangle {
                        required property int index
                        width: 7 * root.s; height: 8 * root.s
                        color: index < Math.round(Pomodoro.progress * 20) ? Theme.accent : Theme.containerHigh
                    }
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6 * root.s
                component Key: Tile { implicitWidth: 40 * root.s; implicitHeight: 34 * root.s; radius: 8 }
                Key { icon: Pomodoro.running ? "\uf04c" : "\uf04b"; active: Pomodoro.running; onClicked: Pomodoro.toggle() }
                Key { icon: "\uf051"; onClicked: Pomodoro.advance(false) }
                Key { icon: "\uf01e"; onClicked: Pomodoro.reset() }
                Key { // click to change focus/break lengths
                    implicitWidth: 58 * root.s
                    icon: Pomodoro.presets[Pomodoro.preset][0] + "/" + Pomodoro.presets[Pomodoro.preset][1]
                    onClicked: Pomodoro.cycle()
                }
            }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Pomodoro.done + " rounds done"; color: Theme.muted; font.pixelSize: 10 * root.s }
        }
    }
}
