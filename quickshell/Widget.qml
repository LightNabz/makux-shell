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
    readonly property var frames: ["window", "card", "none"]
    readonly property string frame: info?.frame ?? (sticker ? "none" : "window")

    width: content.item?.width ?? 0
    height: content.item?.height ?? 0
    rotation: sticker ? [0, -6, 7][style % 3] : 0

    Binding on x { when: !drag.drag.active; value: Math.max(0, Math.min(widget.parent.width - widget.width, (widget.info?.x ?? 0) * widget.parent.width)); restoreMode: Binding.RestoreNone }
    Binding on y { when: !drag.drag.active; value: Math.max(0, Math.min(widget.parent.height - widget.height, (widget.info?.y ?? 0) * widget.parent.height)); restoreMode: Binding.RestoreNone }

    function resize(d) { WidgetStore.update(modelData, { size: Math.max(0.4, Math.min(3, size + d)) }) }

    property bool writing: false // notes: typing instead of dragging
    readonly property bool selected: editing && WidgetStore.selected === modelData
    property bool configuring: false // city / username box
    // what this widget still needs from you, if anything
    readonly property var setting: info?.type === "weather" ? { value: WidgetStore.city, hint: "City name, then Enter" }
                                 : info?.type === "github" ? { value: WidgetStore.github, hint: "GitHub username, then Enter" } : null
    onSelectedChanged: {
        writing = false
        configuring = selected && setting !== null && !setting.value
    }
    Component.onCompleted: configuring = selected && setting !== null && !setting.value
    z: selected ? 1 : 0
    readonly property var views: ({ sticker: stickerView, clock: clockView, weather: weatherView,
        github: githubView, system: systemView, note: noteView, cassette: cassetteView, pomodoro: pomodoroView })
    // these have buttons, so they stay clickable on the locked desktop
    readonly property bool clickable: info?.type === "cassette" || info?.type === "pomodoro"
    Loader { id: content; sourceComponent: widget.views[widget.info?.type] ?? null }

    Component { id: githubView; GithubWidget { s: widget.size; kind: widget.frame; style: widget.style } }
    Component { id: systemView; SysWidget { s: widget.size; kind: widget.frame; style: widget.style } }
    Component {
        id: noteView
        NoteWidget {
            s: widget.size; kind: widget.frame; style: widget.style
            note: widget.info?.text ?? ""
            writing: widget.writing
            onSaved: t => WidgetStore.update(widget.modelData, { text: t })
        }
    }
    Component { id: cassetteView; CassetteWidget { s: widget.size; kind: widget.frame } }
    Component { id: pomodoroView; PomodoroWidget { s: widget.size; kind: widget.frame } }
    Component { id: clockView; ClockWidget { s: widget.size; kind: widget.frame } }
    Component { id: weatherView; WeatherWidget { s: widget.size; kind: widget.frame; style: widget.style } }
    Component {
        id: stickerView
        RetroWindow {
            title: (widget.info?.file ?? "").split("/").pop()
            s: widget.size
            kind: widget.frame
            AnimatedImage {
                source: widget.info?.file ? "file://" + widget.info.file : ""
                height: 160 * widget.size
                width: implicitHeight > 0 ? height * implicitWidth / implicitHeight : height
                mipmap: true
            }
        }
    }

    Rectangle { // edit frame: faint until selected
        anchors { fill: parent; margins: -6 }
        visible: widget.editing
        color: "transparent"
        border { width: widget.selected ? 2 : 1; color: widget.selected ? Theme.accent : Qt.alpha(Theme.cream, 0.3) }
    }
    Repeater { // pixel handles on the corners
        model: widget.selected ? 4 : 0
        Rectangle {
            required property int index
            x: index % 2 ? widget.width + 2 : -10
            y: index > 1 ? widget.height + 2 : -10
            width: 8; height: 8
            color: Theme.cream
            border { width: 1; color: Theme.ink }
        }
    }
    MouseArea {
        id: drag
        anchors.fill: parent
        enabled: widget.editing && !widget.writing
        cursorShape: enabled ? Qt.SizeAllCursor : Qt.ArrowCursor
        drag.target: widget
        drag.minimumX: 0; drag.maximumX: widget.parent.width - widget.width
        drag.minimumY: 0; drag.maximumY: widget.parent.height - widget.height
        onPressed: WidgetStore.selected = widget.modelData
        onReleased: WidgetStore.update(widget.modelData, { x: widget.x / widget.parent.width, y: widget.y / widget.parent.height })
        onWheel: w => widget.resize(w.angleDelta.y > 0 ? 0.1 : -0.1)
    }
    Column { // controls sit below, or above when there's no room
        id: controls
        readonly property bool above: widget.y + widget.height + 110 > widget.parent.height
        visible: widget.selected && !drag.drag.active
        anchors.horizontalCenter: parent.horizontalCenter
        y: above ? -height - 16 : widget.height + 16
        spacing: 8

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: buttons.width + 12; height: 40; radius: 20
            color: Theme.bg
            border { width: 2; color: Theme.cream }
            MouseArea { anchors.fill: parent } // gaps shouldn't deselect
            Row {
                id: buttons
                anchors.centerIn: parent
                spacing: 4
                component Action: Tile { implicitWidth: 28; implicitHeight: 28; radius: 14 }
                Action { icon: "\uf068"; onClicked: widget.resize(-0.1) }
                Action { icon: "\uf067"; onClicked: widget.resize(0.1) }
                Action { // window style: window, card, none
                    visible: !(widget.info?.type === "weather" && widget.style % 3 === 1) // the pill is its own shape
                    icon: "\uf2d0"
                    onClicked: WidgetStore.update(widget.modelData, { frame: widget.frames[(widget.frames.indexOf(widget.frame) + 1) % 3] })
                }
                Action { // look: size of data, paper note, sticker tilt
                    visible: !["clock", "cassette", "pomodoro"].includes(widget.info?.type)
                    icon: "\uf01e"
                    onClicked: WidgetStore.update(widget.modelData, { style: widget.style + 1 })
                }
                Action {
                    visible: widget.setting !== null
                    icon: "\uf013"; active: widget.configuring
                    onClicked: widget.configuring = !widget.configuring
                }
                Action {
                    visible: widget.info?.type === "note"
                    icon: "\uf040"; active: widget.writing
                    onClicked: widget.writing = !widget.writing
                }
                Action { icon: "\uf1f8"; onClicked: WidgetStore.remove(widget.modelData) }
            }
        }
        EnterField {
            id: entry
            anchors.horizontalCenter: parent.horizontalCenter
            visible: widget.configuring
            onVisibleChanged: if (visible) Qt.callLater(entry.grab)
            value: widget.setting?.value ?? ""
            hint: widget.setting?.hint ?? ""
            onSaved: t => {
                if (widget.info.type === "weather") WidgetStore.setCity(t)
                else WidgetStore.setGithub(t)
                widget.configuring = false
            }
        }
    }
}
