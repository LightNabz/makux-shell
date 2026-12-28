pragma Singleton
import qs.maki
import Quickshell
import QtQuick

// reads the public contribution calendar, so it shows exactly what your profile shows
Singleton {
    id: hub
    property var days: [] // [{ date, level }] oldest first
    property string total: ""
    property string status: ""
    property int ticket: 0
    readonly property string user: WidgetStore.github
    readonly property bool wanted: WidgetStore.items.some(w => w.type === "github") || Maki.watches("commits")
    property real fetchedAt: 0
    readonly property int streak: { // today still being empty doesn't break it
        let i = days.length - 1, n = 0
        if (i >= 0 && !days[i].level) i--
        while (i >= 0 && days[i].level) { n++; i-- }
        return n
    }

    onUserChanged: { days = []; total = ""; refresh() }
    onWantedChanged: refresh()
    Timer {
        interval: hub.days.length && !hub.status ? 1800000 : 60000
        repeat: true; running: hub.wanted
        onTriggered: hub.refresh()
    }

    function parse(html) {
        const cell = /data-date="(\d{4}-\d\d-\d\d)"[^>]*data-level="(\d)"/g
        const found = []
        let m
        while ((m = cell.exec(html)) !== null) found.push({ date: m[1], level: Number(m[2]) })
        return found.sort((a, b) => a.date.localeCompare(b.date))
    }
    function refresh() {
        if (!wanted) return
        if (!user) { status = "Set your username in edit mode"; return }
        const id = ++ticket
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || id !== hub.ticket) return
            if (x.status !== 200) { hub.status = x.status === 404 ? "User not found" : "Offline, retrying"; return }
            const found = hub.parse(x.responseText)
            if (!found.length) { hub.status = "Couldn't read the calendar"; return }
            hub.days = found
            hub.fetchedAt = Date.now()
            hub.total = x.responseText.match(/([\d,]+)\s+contributions?\s+in the last year/)?.[1] ?? ""
            hub.status = ""
        }
        if (!days.length) status = "Loading..."
        x.open("GET", "https://github.com/users/" + encodeURIComponent(user) + "/contributions")
        x.send()
    }
}
