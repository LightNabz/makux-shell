import qs.maki
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: box
    property string dir
    property string selected
    property bool live: false // rescan while on screen
    property bool gifs: false
    property var files: []
    signal picked(string path)
    Layout.fillWidth: true
    Layout.fillHeight: true
    radius: Theme.radius + 2
    color: Theme.surface

    Process {
        id: scan
        command: ["sh", "-c", "mkdir -p \"$1\"; find -L \"$1\" -maxdepth 1 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname \"$2\" \\) | sort", "_", box.dir, box.gifs ? "*.gif" : ""]
        stdout: StdioCollector {
            onStreamFinished: {
                const next = text.split("\n").filter(l => l)
                // only reassign on change, so scrolling is not reset
                if (next.join("\n") !== box.files.join("\n")) box.files = next
            }
        }
    }
    Timer {
        interval: 1500; repeat: true; triggeredOnStart: true
        running: box.live
        onTriggered: scan.running = true
    }

    GridView {
        id: grid
        anchors { fill: parent; margins: 6 }
        clip: true
        cellWidth: width / 4
        cellHeight: 72
        model: box.files
        delegate: Item {
            id: cell
            required property string modelData
            width: grid.cellWidth
            height: grid.cellHeight
            Rectangle {
                anchors { fill: parent; margins: 3 }
                color: Theme.raised
                border.width: 2
                border.color: box.selected === cell.modelData ? Theme.cream : "transparent"
                Image {
                    anchors { fill: parent; margins: 2 }
                    source: "file://" + cell.modelData
                    sourceSize.width: 192
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    clip: true
                }
                MouseArea { anchors.fill: parent; onClicked: box.picked(cell.modelData) }
            }
        }
    }
    Txt {
        anchors.centerIn: parent
        visible: grid.count === 0
        text: "Drop images in " + box.dir.replace(/^\/home\/[^\/]+/, "~")
        color: Theme.muted
    }
    Tile { // the folders are hidden, so give a way in
        visible: box.gifs
        anchors { right: parent.right; bottom: parent.bottom; margins: 6 }
        implicitWidth: 30; implicitHeight: 30
        icon: "\uf07c"
        onClicked: {
            Quickshell.execDetached(["sh", "-c", "mkdir -p \"$1\" && xdg-open \"$1\"", "_", box.dir])
            // get the overlays out of the way so the file manager is visible
            WidgetStore.editing = false
            Maki.editing = false
        }
    }
}
