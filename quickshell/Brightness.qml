pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// One slider for two stages: the hardware backlight (if any), then hyprsunset
// gamma to go darker than the screen can on its own.
Singleton {
    id: root
    property real level: 1 // slider position, 0..1
    property bool backlight: false
    property bool dimmed: false // idle dimming, never saved
    signal stepped() // changed by a key, so show the pop-up
    readonly property real split: backlight ? 0.3 : 1 // below this is software dimming
    readonly property int floor: 20 // lowest gamma %, so the screen never goes black

    function step(d) { set(level + d); stepped() }
    function dim(on) { dimmed = on; apply() }
    function set(p) {
        dimmed = false
        level = Math.max(0, Math.min(1, p))
        Theme.prefs.brightness = level
        if (!throttle.running) throttle.start()
    }
    function refresh() { query.running = true }
    // night light shares hyprsunset: temperature only, gamma is left alone
    readonly property string warmth: Theme.prefs.nightLight ? String(Theme.prefs.nightTemp) : ""
    onWarmthChanged: if (started) night()
    function night() {
        Quickshell.execDetached(["hyprctl", "hyprsunset"].concat(warmth ? ["temperature", warmth] : ["identity"]))
    }
    function apply() {
        const v = dimmed ? level * 0.4 : level
        const gamma = v >= split ? 100 : Math.round(floor + (100 - floor) * v / split)
        Quickshell.execDetached(["hyprctl", "hyprsunset", "gamma", String(gamma)])
        if (!backlight) return
        const hw = v <= split ? 1 : Math.round(1 + 99 * (v - split) / (1 - split))
        Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "set", hw + "%"])
    }

    Timer { id: throttle; interval: 60; onTriggered: root.apply() } // dragging fires a lot

    // start hyprsunset unless something else already has
    Process { running: true; command: ["sh", "-c", "pgrep -x hyprsunset >/dev/null || exec hyprsunset -i"] }
    Timer { // give it and the saved settings a moment
        interval: 800; running: true
        onTriggered: { root.level = Theme.prefs.brightness; root.refresh() }
    }

    property bool started: false
    Process {
        id: query
        command: ["brightnessctl", "-c", "backlight", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const hw = parseInt(text.split(",")[3])
                root.backlight = !isNaN(hw)
                // follow changes made elsewhere, e.g. the laptop's brightness keys
                if (!root.backlight || root.dimmed || hw <= 1) return
                const wasDimmed = root.level < root.split
                root.level = root.split + (1 - root.split) * (hw - 1) / 99
                if (root.started && wasDimmed) root.apply() // lift the software dimming too
            }
        }
        onExited: if (!root.started) { root.started = true; root.apply(); root.night() }
    }
}
