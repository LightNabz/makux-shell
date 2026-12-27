import QtQuick

Loader {
    id: root
    property real s: 1
    property string kind: "window"
    readonly property var player: Media.current
    readonly property bool playing: player?.isPlaying ?? false
    readonly property real progress: player && player.length > 0 ? Math.max(0, Math.min(1, player.position / player.length)) : 0
    Timer { interval: 1000; repeat: true; running: root.playing; onTriggered: root.player.positionChanged() }
    sourceComponent: framed

    Component {
        id: framed
        RetroWindow { title: "CASSETTE"; s: root.s; kind: root.kind; Loader { sourceComponent: tape } }
    }
    Component {
        id: tape
        Rectangle {
            width: 270 * root.s; height: 196 * root.s
            radius: 12 * root.s
            color: Theme.containerHigh
            border { width: 2; color: Theme.cream }

            Rectangle { // paper label
                x: 12 * root.s; y: 10 * root.s
                width: parent.width - 24 * root.s; height: 42 * root.s
                radius: 4
                color: Theme.cream
                Rectangle { width: parent.width; height: 5 * root.s; anchors.bottom: parent.bottom; color: Theme.accent }
                Column {
                    x: 8 * root.s; y: 4 * root.s
                    width: parent.width - 16 * root.s
                    Txt { width: parent.width; text: root.player?.trackTitle || "No tape inside"; color: Theme.ink; font.bold: true; font.pixelSize: 12 * root.s }
                    Txt { width: parent.width; text: root.player?.trackArtist ?? ""; color: Theme.ink; font.pixelSize: 10 * root.s }
                }
            }
            Rectangle { // reel window
                anchors.horizontalCenter: parent.horizontalCenter
                y: 62 * root.s
                width: 210 * root.s; height: 72 * root.s
                radius: height / 2
                color: Theme.bg
                Reel { x: 7 * root.s; anchors.verticalCenter: parent.verticalCenter; s: root.s; fill: 1 - root.progress; spinning: root.playing }
                Reel { x: parent.width - width - 7 * root.s; anchors.verticalCenter: parent.verticalCenter; s: root.s; fill: root.progress; spinning: root.playing }
            }
            Row {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 10 * root.s }
                spacing: 8 * root.s
                component Key: Tile { implicitWidth: 54 * root.s; implicitHeight: 40 * root.s; radius: 8; iconSize: 18 * root.s }
                Key { icon: "\uf048"; onClicked: root.player?.previous() }
                Key { icon: root.playing ? "\uf04c" : "\uf04b"; active: root.playing; onClicked: root.player?.togglePlaying() }
                Key { icon: "\uf051"; onClicked: root.player?.next() }
            }
        }
    }
}
