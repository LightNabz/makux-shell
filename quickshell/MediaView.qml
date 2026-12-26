import QtQuick
import QtQuick.Layouts

// Every open media player. Tap a row to keep it on Home, tap again to let go.
ListView {
    id: view
    clip: true
    spacing: 6
    model: Media.list

    // same fade and rise as Page
    transform: Translate { id: shift }
    onVisibleChanged: if (visible) enter.restart()
    ParallelAnimation {
        id: enter
        NumberAnimation { target: view; property: "opacity"; from: 0; to: 1; duration: Theme.slow }
        NumberAnimation { target: shift; property: "y"; from: 18; to: 0; duration: Theme.slow; easing.type: Easing.OutCubic }
    }

    delegate: Rectangle {
        id: row
        required property var modelData
        readonly property bool shown: modelData === Media.current
        readonly property color ink: shown ? Theme.ink : Theme.cream
        width: ListView.view.width
        height: 56
        radius: Theme.radius
        color: shown ? Theme.accent : Theme.surface

        Txt { x: 14; anchors.verticalCenter: parent.verticalCenter; text: Media.isMusic(row.modelData) ? "\uf001" : "\uf03d"; color: row.ink }
        Column {
            x: 44; width: parent.width - 90
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Txt { width: parent.width; text: row.modelData.trackTitle || "Nothing playing"; color: row.ink }
            Txt {
                width: parent.width; font.pixelSize: 11; color: row.ink
                text: [row.modelData.trackArtist, row.modelData.identity, Media.pinned === row.modelData ? "pinned" : ""].filter(s => s).join(" · ")
            }
        }
        MouseArea { anchors.fill: parent; onClicked: Media.pin(row.modelData) }
        Txt {
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            text: row.modelData.isPlaying ? "\uf04c" : "\uf04b"; color: row.ink
            MouseArea { anchors.fill: parent; anchors.margins: -10; onClicked: row.modelData.togglePlaying() }
        }
    }
}
