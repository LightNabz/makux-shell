import QtQuick

// x/y are saved as fractions of the screen; scroll resizes while editing
Item {
    id: widget
    required property string modelData
    readonly property var info: WidgetStore.items.find(w => w.id === modelData) ?? null
    readonly property bool editing: WidgetStore.editing
    readonly property bool sticker: info?.type === "sticker"
    readonly property real size: info?.size ?? 1
    readonly property int style: info?.style ?? 0

    width: content.item?.width ?? 0
    height: content.item?.height ?? 0
    rotation: sticker ? [0, 0, -6, 7][style % 4] : 0

    Binding on x { when: !drag.drag.active; value: Math.max(0, Math.min(widget.parent.width - widget.width, (widget.info?.x ?? 0) * widget.parent.width)); restoreMode: Binding.RestoreNone }
    Binding on y { when: !drag.drag.active; value: Math.max(0, Math.min(widget.parent.height - widget.height, (widget.info?.y ?? 0) * widget.parent.height)); restoreMode: Binding.RestoreNone }

    function resize(d) { WidgetStore.update(modelData, { size: Math.max(0.4, Math.min(3, size + d)) }) }

    readonly property var views: ({ sticker: stickerView, clock: clockView, weather: weatherView })
    Loader { id: content; sourceComponent: widget.views[widget.info?.type] ?? null }

    Component { id: clockView; ClockWidget { s: widget.size; style: widget.style } }
    Component { id: weatherView; WeatherWidget { s: widget.size; style: widget.style } }
    Component {
        id: stickerView
        Loader { // styles 1 and 2 frame it, 2 and 3 tilt it
            sourceComponent: widget.style % 4 === 1 || widget.style % 4 === 2 ? framed : gif
            Component {
                id: gif
                AnimatedImage {
                    source: widget.info?.file ? "file://" + widget.info.file : ""
                    height: 160 * widget.size
                    width: implicitHeight > 0 ? height * implicitWidth / implicitHeight : height
                    mipmap: true
                }
            }
            Component {
                id: framed
                RetroWindow {
                    title: (widget.info?.file ?? "").split("/").pop()
                    s: widget.size
                    Loader { sourceComponent: gif }
                }
            }
        }
    }

    Rectangle { // edit frame
        anchors { fill: parent; margins: -4 }
        visible: widget.editing
        color: "transparent"
        border { width: 2; color: Theme.accent }
        radius: Theme.radius
    }
    MouseArea {
        id: drag
        anchors.fill: parent
        enabled: widget.editing
        cursorShape: enabled ? Qt.SizeAllCursor : Qt.ArrowCursor
        drag.target: widget
        drag.minimumX: 0; drag.maximumX: widget.parent.width - widget.width
        drag.minimumY: 0; drag.maximumY: widget.parent.height - widget.height
        onReleased: WidgetStore.update(widget.modelData, { x: widget.x / widget.parent.width, y: widget.y / widget.parent.height })
        onWheel: w => widget.resize(w.angleDelta.y > 0 ? 0.1 : -0.1)
    }
    Row {
        visible: widget.editing
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.bottom; topMargin: 10 }
        spacing: 4
        Tile { implicitWidth: 28; implicitHeight: 28; icon: "\uf01e"; onClicked: WidgetStore.update(widget.modelData, { style: widget.style + 1 }) }
        Tile { implicitWidth: 28; implicitHeight: 28; icon: "\uf00d"; onClicked: WidgetStore.remove(widget.modelData) }
    }
}
