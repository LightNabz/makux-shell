pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: theme
    // fixed warm surfaces
    readonly property color bg: tinted("#111110")
    readonly property color surface: tinted("#181715")
    readonly property color raised: tinted("#22201d")
    readonly property color cream: "#e6e0d4"
    readonly property color ink: "#111110"
    readonly property color muted: "#968f83"
    function tinted(c) { return prefs.tint ? Qt.tint(c, Qt.alpha(accent, 0.07)) : c }
    readonly property string timeFormat: prefs.clock24 ? "HH:mm" : "h:mm AP"
    // wallpaper-driven (colors.json, hot reloaded)
    property color accent: prefs.accent || json.accent
    Behavior on accent { ColorAnimation { duration: 450 } }
    readonly property int quick: 140
    readonly property int slow: 320
    readonly property string wallpaper: prefs.wallpaper || json.wallpaper || Quickshell.env("HOME") + "/Pictures/wall.png"

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int radius: prefs.radius
    readonly property int barHeight: prefs.barHeight
    readonly property int barInset: prefs.barInset

    readonly property bool barTop: prefs.barPosition === "top"

    readonly property string barStyle: prefs.barStyle
    readonly property bool barIslands: barStyle === "islands"
    readonly property int barGap: barStyle === "attached" ? 0 : 8

    // tonal surfaces mixed from the accent
    readonly property color container: Qt.tint(bg, Qt.alpha(accent, 0.14))
    readonly property color containerHigh: Qt.tint(bg, Qt.alpha(accent, 0.3))

    // your own stickers and Maki art live here, out of ~/Pictures
    readonly property string dataDir: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/nabz-shell"

    // saved by the settings view
    property alias prefs: prefs
    function setWallpaper(path) {
        prefs.wallpaper = path
        Quickshell.execDetached(["matugen", "image", path, "-m", "dark", "--source-color-index", "0", "-t", prefs.scheme])
    }
    function reset() {
        Object.assign(prefs, { accent: "", radius: 8, barHeight: 34, barInset: 100, tint: true, crisp: true,
            clock24: true, barDate: false, barPosition: "bottom", nightTemp: 4000, barMedia: true, barTray: true, barStyle: "attached", wsCount: 5, wsStyle: "dots",
            barLeft: ["workspaces"], barCenter: ["island"], barRight: ["media", "tray", "status", "audio", "mic", "battery", "network", "bell", "center"], stickers: [], volStyle: "number", batStyle: "number", dnd: false, notifySeconds: 5 })
    }
    FileView {
        path: Quickshell.shellPath("settings.json")
        onAdapterUpdated: writeAdapter()
        onLoaded: { // slot new modules into an already saved layout, once each
            const sides = ["barLeft", "barCenter", "barRight"]
            const used = id => sides.some(k => prefs[k].includes(id))
            if (prefs.barVersion < 2) {
                const right = [...prefs.barRight]
                for (const [id, before] of [["audio", "network"], ["bell", "center"]]) {
                    if (used(id)) continue
                    const at = right.indexOf(before)
                    right.splice(at < 0 ? right.length : at, 0, id)
                }
                prefs.barRight = right
            }
            if (prefs.barVersion < 3) { // mic split off: it goes right after the speaker
                const side = sides.find(k => prefs[k].includes("audio"))
                if (side && !used("mic")) {
                    const list = [...prefs[side]]
                    list.splice(list.indexOf("audio") + 1, 0, "mic")
                    prefs[side] = list
                }
                prefs.barVersion = 3
            }
            if (prefs.barVersion < 4) { // battery: before the network icon, invisible on desktops
                if (!used("battery")) {
                    const right = [...prefs.barRight]
                    const at = right.indexOf("network")
                    right.splice(at < 0 ? right.length : at, 0, "battery")
                    prefs.barRight = right
                }
                prefs.barVersion = 4
            }
        }
        JsonAdapter {
            id: prefs
            property string wallpaper: ""
            property string accent: "" // empty = follow wallpaper
            property int radius: 8
            property int barHeight: 34
            property int barInset: 100
            property string name: ""
            property string tagline: ""
            property string avatar: "" // empty = ~/.face
            property string avatarShape: "circle"
            property string scheme: "scheme-tonal-spot"
            property bool tint: true
            property bool crisp: true
            property bool clock24: true
            property bool barDate: false
            property bool barMedia: true
            property bool barTray: true
            property bool dnd: false
            property int notifySeconds: 5
            property real brightness: 1
            property bool nightLight: false
            property int nightTemp: 4000
            property bool recordAudio: false
            property string barPosition: "bottom"
            property string barStyle: "attached"
            property int wsCount: 5
            property string wsStyle: "dots"
            property var barLeft: ["workspaces"]
            property var barCenter: ["island"]
            property var barRight: ["media", "tray", "status", "network", "center"]
            property var stickers: []
            property int barVersion: 0
            property string volStyle: "number"
            property string batStyle: "number"
        }
    }

    FileView {
        path: Quickshell.shellPath("colors.json")
        watchChanges: true
        onFileChanged: reload()
        JsonAdapter {
            id: json
            property string accent: "#d9a066"
            property string wallpaper: ""
        }
    }
}
