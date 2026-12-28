pragma Singleton
import Quickshell
import QtQuick

// lives outside the widget so restyling or moving it never resets the timer
Singleton {
    id: pomo
    readonly property var presets: [[25, 5, 15], [50, 10, 20], [15, 3, 10]] // focus, break, long break
    property int preset: 0
    property string phase: "focus" // focus | break | long
    property int done: 0 // focus rounds finished
    property bool running: false
    property real endAt: 0
    property int left: duration("focus")
    signal finished(bool focus)
    readonly property real progress: 1 - left / duration(phase)

    function duration(p) { return presets[preset][p === "focus" ? 0 : p === "break" ? 1 : 2] * 60 }
    function go(p) { running = false; phase = p; left = duration(p) }
    function toggle() {
        if (!running) endAt = Date.now() + left * 1000
        running = !running
    }
    function reset() { done = 0; go("focus") }
    function cycle() { preset = (preset + 1) % presets.length; reset() }
    function advance(counted) {
        if (phase === "focus") {
            if (counted) done++
            go(counted && done % 4 === 0 ? "long" : "break")
        } else go("focus")
    }
    Timer {
        interval: 250; repeat: true; running: pomo.running
        onTriggered: {
            pomo.left = Math.max(0, Math.ceil((pomo.endAt - Date.now()) / 1000))
            if (pomo.left > 0) return
            const focus = pomo.phase === "focus"
            pomo.advance(true)
            pomo.finished(focus)
            Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Pomodoro",
                focus ? "Focus done" : "Break over", focus ? "Go take a break." : "Back to it."])
        }
    }
}
