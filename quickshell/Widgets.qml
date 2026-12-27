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
    mask: editing ? null : clickThrough
    Region { id: clickThrough }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: WidgetStore.editing = false

        Repeater {
            model: ScriptModel { // only adds/removes changed ids, so GIFs don't restart
                values: WidgetStore.items.filter(w => w.screen === layer.screen.name
                    || (layer.screen === Quickshell.screens[0] && !Quickshell.screens.some(s => s.name === w.screen))).map(w => w.id)
            }
            Widget {}
        }

        Column {
            visible: layer.editing
            anchors { top: parent.top; topMargin: 48; horizontalCenter: parent.horizontalCenter }
            spacing: 10
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                Chips {
                    options: [{ label: "+ Clock", value: "clock" }, { label: "+ Weather", value: "weather" }, { label: "+ Sticker", value: "sticker" }, { label: "Done", value: "done" }]
                    onPicked: v => {
                        if (v === "clock" || v === "weather") WidgetStore.add(v, layer.screen.name)
                        else if (v === "sticker") layer.picking = !layer.picking
                        else WidgetStore.editing = false
                    }
                }
            }
            Rectangle {
                visible: WidgetStore.items.some(w => w.type === "weather")
                anchors.horizontalCenter: parent.horizontalCenter
                width: 280; height: 34; radius: 17
                color: Theme.raised
                TextInput {
                    id: cityInput
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: Theme.cream
                    font { family: Theme.font; pixelSize: 13 }
                    onAccepted: WidgetStore.setCity(text)
                    Binding on text { value: WidgetStore.city }
                    Txt { anchors.verticalCenter: parent.verticalCenter; visible: !cityInput.text; text: "City name, then Enter"; color: Theme.muted }
                }
            }
            ImageGrid {
                visible: layer.picking
                width: 440; height: 200
                dir: Quickshell.env("HOME") + "/Pictures/Stickers"
                gifs: true
                live: visible && layer.editing
                onPicked: path => { WidgetStore.add("sticker", layer.screen.name, path); layer.picking = false }
            }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "Drag to move, scroll to resize, Esc to finish" }
        }
    }
}
