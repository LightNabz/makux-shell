import Quickshell
import Quickshell.Wayland
import QtQuick

// one layer per screen: under windows normally, on top while editing
PanelWindow {
    id: layer
    readonly property bool editing: WidgetStore.editing
    property bool picking: false
    onEditingChanged: picking = false

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: editing ? Qt.alpha(Theme.bg, 0.6) : "transparent"
    WlrLayershell.layer: editing ? WlrLayer.Overlay : WlrLayer.Bottom
    WlrLayershell.keyboardFocus: editing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "qs-widgets"
    // locked: clicks fall through, except on widgets that have buttons
    property int count: 0 // bumps when widgets come and go
    readonly property var clickable: {
        const found = []
        for (let i = 0; i < count; i++) {
            const item = widgets.itemAt(i)
            if (item?.clickable) found.push(item)
        }
        return found
    }
    mask: editing ? null : hotZones
    Region { id: hotZones; regions: spots.instances }
    Variants {
        id: spots
        model: layer.clickable
        Region { required property var modelData; item: modelData }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: {
            if (layer.picking) layer.picking = false
            else WidgetStore.editing = false
        }

        Repeater { // dot grid, only while arranging
            model: layer.editing ? Math.ceil(layer.width / 48) * Math.ceil(layer.height / 48) : 0
            Rectangle {
                required property int index
                readonly property int cols: Math.ceil(layer.width / 48)
                x: (index % cols) * 48 + 23; y: Math.floor(index / cols) * 48 + 23
                width: 2; height: 2
                color: Qt.alpha(Theme.cream, 0.18)
            }
        }
        MouseArea { // click the empty desktop to deselect
            anchors.fill: parent
            enabled: layer.editing
            onClicked: { WidgetStore.selected = ""; layer.picking = false }
        }

        Repeater {
            id: widgets
            onItemAdded: layer.count = count
            onItemRemoved: layer.count = count
            model: ScriptModel { // only adds/removes changed ids, so GIFs don't restart
                values: WidgetStore.items.filter(w => w.screen === layer.screen.name
                    || (layer.screen === Quickshell.screens[0] && !Quickshell.screens.some(s => s.name === w.screen))).map(w => w.id)
            }
            Widget {}
        }

        WidgetDock {
            id: dock
            visible: layer.editing
            picking: layer.picking
            x: (layer.width - width) / 2
            y: 40
            z: 2
            onDone: WidgetStore.editing = false
            onPicked: type => {
                layer.picking = type === "sticker" && !layer.picking
                if (type !== "sticker") WidgetStore.add(type, layer.screen.name)
            }
        }
        RetroWindow {
            visible: layer.editing && layer.picking
            anchors.horizontalCenter: dock.horizontalCenter
            y: dock.y + dock.height + 12
            z: 3
            title: "PICK A STICKER"
            ImageGrid {
                width: 440; height: 210
                dir: Quickshell.env("HOME") + "/Pictures/Stickers"
                gifs: true
                live: layer.picking && layer.editing
                onPicked: path => { WidgetStore.add("sticker", layer.screen.name, path); layer.picking = false }
            }
        }
    }
}
