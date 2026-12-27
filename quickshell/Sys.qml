pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// RAM and root disk usage 0..1, only while a monitor widget exists
Singleton {
    id: sys
    property real ram: 0
    property real disk: 0
    readonly property bool wanted: WidgetStore.items.some(w => w.type === "system")

    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: {
            const kb = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))?.[1] ?? 0)
            sys.ram = 1 - kb("MemAvailable") / kb("MemTotal")
        }
    }
    Process {
        id: df
        command: ["df", "-P", "/"]
        stdout: StdioCollector {
            onStreamFinished: sys.disk = parseInt(text.trim().split("\n")[1]?.split(/\s+/)[4] ?? "0") / 100
        }
    }
    Timer { interval: 2000; repeat: true; triggeredOnStart: true; running: sys.wanted; onTriggered: mem.reload() }
    Timer { interval: 60000; repeat: true; triggeredOnStart: true; running: sys.wanted; onTriggered: df.running = true }
}
