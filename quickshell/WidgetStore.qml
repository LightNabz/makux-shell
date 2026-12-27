pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// desktop widget layout, kept apart from settings.json so a reset can't wipe it
Singleton {
    id: store
    property bool editing: false
    readonly property var items: data.items
    readonly property string city: data.city
    function setCity(name) { data.city = name.trim() }

    function add(type, screen, file) {
        data.items = [...data.items, { id: type + Date.now(), type: type, screen: screen, file: file ?? "",
            x: 0.4, y: 0.3, size: 1, style: 0 }]
    }
    function update(id, change) { data.items = [...data.items].map(w => w.id === id ? Object.assign({}, w, change) : w) }
    function remove(id) { data.items = [...data.items].filter(w => w.id !== id) }

    FileView {
        path: Quickshell.shellPath("widgets.json")
        onAdapterUpdated: writeAdapter()
        JsonAdapter { id: data; property var items: []; property string city: "" }
    }
}
