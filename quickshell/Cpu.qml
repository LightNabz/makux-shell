pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// CPU load 0..1, only polled while a sticker asks for it
Singleton {
    id: cpu
    property real load: 0
    property var last: [0, 0]
    readonly property bool wanted: Theme.prefs.stickers.some(s => s.mode === "cpu") || WidgetStore.items.some(w => w.type === "system")

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const f = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
            const total = f.reduce((a, b) => a + b, 0), idle = f[3] + f[4]
            if (cpu.last[0] && total > cpu.last[0])
                cpu.load = 1 - (idle - cpu.last[1]) / (total - cpu.last[0])
            cpu.last = [total, idle]
        }
    }
    Timer { interval: 2000; repeat: true; running: cpu.wanted; onTriggered: stat.reload() }
}
