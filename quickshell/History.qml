pragma Singleton
import Quickshell
import QtQuick

// past notifications, newest first; kept until the shell restarts
Singleton {
    id: root
    property var items: []
    property int unread: 0
    property int nextId: 0
    function add(n) {
        if (n.transient) return
        items = [{ id: nextId++, app: n.appName, summary: n.summary, body: n.body, time: new Date() }, ...items].slice(0, 50)
        unread++
    }
    function remove(id) { items = items.filter(i => i.id !== id) }
    function clear() { items = []; unread = 0 }
}
