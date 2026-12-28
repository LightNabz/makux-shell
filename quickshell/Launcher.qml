import qs.maki
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick

// Spotlight: apps, actions, maths, files, web, "> command"; also the clipboard and emoji pickers
PanelWindow {
    id: win
    property string mode: "apps"
    property var clips: []
    property var emojis: []
    readonly property bool grid: mode === "emoji"
    readonly property int current: grid ? emojiGrid.currentIndex : list.currentIndex
    property var files: []
    property string filesFor: ""
    signal action(string name)
    readonly property string query: input.text.trim()

    readonly property var actions: [
        { title: "Settings", words: "preferences wallpaper profile theme", id: "settings" },
        { title: "Edit desktop widgets", words: "widget clock sticker desktop", id: "widgets" },
        { title: "Test Maki-chan", words: "maki tsundere say", id: "maki" },
        { title: "Maki-chan rules", words: "maki tsundere edit customize", id: "makiEdit" },
        { title: "Power menu", words: "shutdown power off reboot restart", id: "power" },
        { title: "Lock screen", words: "lock", id: "lock" },
        { title: "Suspend", words: "sleep suspend", id: "suspend" },
        { title: "Clipboard history", words: "clipboard paste", id: "clip" },
        { title: "Emoji picker", words: "emoji emoticon smiley", id: "emoji" },
        { title: "Screenshot region", words: "screenshot capture", id: "shot" },
        { title: "Toggle Do Not Disturb", words: "dnd notifications", id: "dnd" }
    ]

    function score(a, q) {
        const n = a.name.toLowerCase()
        if (n.startsWith(q)) return 0
        if (n.includes(" " + q)) return 1
        if (n.includes(q)) return 2
        return ((a.genericName || "") + " " + (a.keywords || []).join(" ")).toLowerCase().includes(q) ? 3 : -1
    }
    function calc(s) {
        if (!/^[\d\s.+\-*\/%^()]+$/.test(s) || !/\d\s*[+\-*\/%^]/.test(s)) return null
        try {
            const v = Function("return (" + s.replace(/\^/g, "**").replace(/(^|[^\d.])0+(?=\d)/g, "$1") + ")")()
            return Number.isFinite(v) ? String(Number(v.toPrecision(12))) : null
        } catch (e) { return null }
    }

    readonly property var results: {
        const q = query.toLowerCase()
        if (mode === "clip")
            return clips.filter(c => c.toLowerCase().includes(q)).map(c => ({
                kind: "Clip", glyph: "\uf0ea", raw: c,
                title: c.replace(/^\d+\t/, "").replace(/^\[\[ binary data (.*) \]\]$/, "Image, $1") }))
        if (mode === "emoji") {
            const terms = q.split(/\s+/).filter(t => t)
            const found = emojis.filter(e => terms.every(t => e.words.includes(t)))
            // names that start with the query come first
            return q ? found.filter(e => e.title.startsWith(q)).concat(found.filter(e => !e.title.startsWith(q))) : found
        }
        if (q.startsWith(">")) {
            const cmd = query.slice(1).trim()
            return cmd ? [{ kind: "Run", glyph: "\uf120", title: cmd }] : []
        }
        if (q.startsWith("remind ")) {
            const r = Maki.parse(query.slice(7))
            return [{ kind: "Remind", glyph: "\uf0f3", spec: query.slice(7),
                      title: !Maki.enabled ? "Maki-chan is off. Enable her in Maki-chan rules"
                           : r ? r.when + ": " + r.text : "Try: remind 30m laundry, or remind 21:00 sleep" }]
        }
        const out = []
        const sum = calc(q)
        if (sum !== null) out.push({ kind: "Copy", glyph: "=", title: sum })
        const apps = [...DesktopEntries.applications.values]
            .map(a => ({ a: a, s: q ? score(a, q) : 0 }))
            .filter(x => x.s >= 0)
            .sort((x, y) => x.s - y.s || x.a.name.localeCompare(y.a.name))
        for (const x of (q ? apps.slice(0, 6) : apps))
            out.push({ kind: "App", glyph: "\uf2d0", title: x.a.name, icon: Quickshell.iconPath(x.a.icon, true), entry: x.a })
        if (!q) return out
        for (const c of actions)
            if ((c.title + " " + c.words).toLowerCase().includes(q))
                out.push({ kind: "Action", glyph: "\uf0e7", title: c.title, id: c.id })
        if (filesFor === query)
            for (const f of files)
                out.push({ kind: "File", glyph: "\uf15b", title: f.replace(/^\/home\/[^\/]+/, "~"), path: f })
        out.push({ kind: "Web", glyph: "\uf0ac", title: "Search the web for " + query })
        return out
    }

    property bool shown: false
    function show(m, s) {
        if (shown && mode === m) { shown = false; return }
        screen = s
        mode = m
        input.text = ""
        files = []
        list.currentIndex = 0
        emojiGrid.currentIndex = 0
        if (m === "clip") history.running = true
        shown = true
        input.forceActiveFocus()
    }
    function pick(r) {
        if (!r) return
        const q = query
        shown = false
        if (r.kind === "Remind") Maki.remind(r.spec)
        else if (r.kind === "Emoji") Quickshell.execDetached(["wl-copy", "--", r.glyph])
        else if (r.kind === "App") r.entry.execute()
        else if (r.kind === "Action") win.action(r.id)
        else if (r.kind === "File") Quickshell.execDetached(["xdg-open", r.path])
        else if (r.kind === "Copy") Quickshell.execDetached(["wl-copy", "--", r.title])
        else if (r.kind === "Run") Quickshell.execDetached(["kitty", "--hold", "sh", "-c", r.title])
        else if (r.kind === "Web") Quickshell.execDetached(["xdg-open", "https://duckduckgo.com/?q=" + encodeURIComponent(q)])
        else Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "_", r.raw])
    }

    visible: shown || fade.running
    mask: Region { item: card }
    anchors.top: true
    margins.top: screen ? screen.height * 0.2 : 200
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 580
    implicitHeight: 392
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "qs-launcher"

    HyprlandFocusGrab { windows: [win]; active: win.shown; onCleared: win.shown = false }

    FileView {
        path: Quickshell.shellPath("emoji.tsv")
        onLoaded: win.emojis = text().split("\n").filter(l => l).map(l => {
            const [glyph, name, extra] = l.split("\t")
            return { kind: "Emoji", glyph: glyph, title: name, words: (name + " " + extra).toLowerCase() }
        })
    }
    Process {
        id: history
        command: ["cliphist", "list"]
        stdout: StdioCollector { onStreamFinished: win.clips = text.split("\n").filter(l => l) }
    }
    Process { id: remover; onExited: history.running = true }
    Process {
        id: finder
        property string query
        command: ["sh", "-c", "timeout 2 find \"$HOME\" -maxdepth 4 \\( -name '.*' -o -name node_modules \\) -prune -o -iname \"*$1*\" -print | head -n 6", "_", query]
        stdout: StdioCollector {
            onStreamFinished: { win.files = text.split("\n").filter(l => l); win.filesFor = finder.query }
        }
    }
    Timer {
        id: debounce
        interval: 200
        onTriggered: {
            if (win.mode !== "apps" || win.query.length < 3 || win.query.startsWith(">")) return
            if (finder.running) { restart(); return }
            finder.query = win.query
            finder.running = true
        }
    }

    Rectangle {
        id: card
        width: parent.width
        height: win.grid ? (win.results.length ? 364 : 104) : 56 + (win.results.length ? Math.min(win.results.length, 8) * 40 + 16 : 48)
        clip: true
        opacity: win.shown ? 1 : 0
        scale: win.shown ? 1 : 0.95
        Behavior on opacity { NumberAnimation { id: fade; duration: Theme.quick } }
        Behavior on scale { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack } }
        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        radius: Theme.radius + 6
        color: Theme.bg
        border.color: Theme.raised
        border.width: 2

        Txt { x: 18; y: 17; text: "\uf002"; font.pixelSize: 18; color: Theme.accent }
        TextInput {
            id: input
            anchors { top: parent.top; left: parent.left; right: parent.right; topMargin: 16; leftMargin: 50; rightMargin: 18 }
            clip: true
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 18
            focus: true
            onTextChanged: { list.currentIndex = 0; emojiGrid.currentIndex = 0; debounce.restart() }
            onAccepted: win.pick(win.results[win.current])
            Keys.onPressed: e => { // shift+delete forgets a clipboard entry
                if (win.grid && (e.key === Qt.Key_Left || e.key === Qt.Key_Right)) { // arrows walk the grid
                    if (e.key === Qt.Key_Left) emojiGrid.moveCurrentIndexLeft()
                    else emojiGrid.moveCurrentIndexRight()
                    e.accepted = true
                    return
                }
                const r = win.results[list.currentIndex]
                if (win.mode === "clip" && r && e.key === Qt.Key_Delete && (e.modifiers & Qt.ShiftModifier)) {
                    remover.exec(["sh", "-c", "printf '%s' \"$1\" | cliphist delete", "_", r.raw])
                    e.accepted = true
                }
            }
            Keys.onEscapePressed: win.shown = false
            Keys.onUpPressed: win.grid ? emojiGrid.moveCurrentIndexUp() : list.decrementCurrentIndex()
            Keys.onDownPressed: win.grid ? emojiGrid.moveCurrentIndexDown() : list.incrementCurrentIndex()
            Txt { visible: !input.text; text: win.grid ? "Search emoji" : win.mode === "clip" ? "Search clipboard" : "Search apps, files, maths, > command"; color: Theme.muted; font.pixelSize: 16 }
        }
        Txt {
            x: 18; y: 66
            visible: win.results.length === 0
            text: win.grid ? "No emoji found" : win.mode === "clip" ? "Nothing copied yet" : "Type a command after >"
            color: Theme.muted
        }
        GridView {
            id: emojiGrid
            visible: win.grid
            x: 14; y: 56
            width: 552; height: 264 // 12 columns, 6 rows
            cellWidth: 46; cellHeight: 44
            clip: true
            model: win.grid ? win.results : []
            highlightMoveDuration: Theme.quick
            highlight: Rectangle { radius: 14; color: Theme.cream }
            delegate: Item {
                id: cell
                required property var modelData
                width: emojiGrid.cellWidth
                height: emojiGrid.cellHeight
                Text { // not Txt: emoji need their own font and the native renderer
                    anchors.centerIn: parent
                    text: cell.modelData.glyph
                    font.family: "Noto Color Emoji"
                    font.pixelSize: 22
                    renderType: Text.NativeRendering
                }
                MouseArea { anchors.fill: parent; onClicked: win.pick(cell.modelData) }
            }
        }
        Txt { // name of the selected emoji
            visible: win.grid && win.results.length > 0
            x: 18; y: 334; width: 544
            text: win.results[emojiGrid.currentIndex]?.title ?? ""
            color: Theme.muted
        }
        ListView {
            id: list
            anchors { fill: parent; topMargin: 56; leftMargin: 8; rightMargin: 8; bottomMargin: 8 }
            clip: true
            visible: !win.grid
            model: win.grid ? [] : win.results
            highlightMoveDuration: Theme.quick
            highlightResizeDuration: 0
            highlight: Rectangle { radius: 20; color: Theme.cream }
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                readonly property bool on: ListView.isCurrentItem
                width: list.width
                height: 40
                color: "transparent"
                Image {
                    id: appIcon
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    width: 22; height: 22
                    sourceSize { width: 22; height: 22 }
                    source: row.modelData.icon ?? ""
                }
                Txt {
                    x: 14; anchors.verticalCenter: parent.verticalCenter
                    visible: !row.modelData.icon
                    text: row.modelData.glyph
                    color: row.on ? Theme.ink : Theme.accent
                }
                Txt {
                    anchors { left: parent.left; leftMargin: 44; right: kind.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    text: row.modelData.title
                    color: row.on ? Theme.ink : Theme.cream
                }
                Txt {
                    id: kind
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text: row.modelData.kind
                    font.pixelSize: 11
                    color: row.on ? Theme.ink : Theme.muted
                }
                MouseArea { anchors.fill: parent; onClicked: win.pick(row.modelData) }
            }
        }
    }
}
