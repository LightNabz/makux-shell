pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: net
    property bool ethernet: false
    property bool wifi: false
    readonly property string icon: ethernet ? "\udb80\ude00" : "\uf1eb" // ethernet : wifi

    function refresh() { state.running = true }
    function toggleWifi() { radio.exec(["nmcli", "radio", "wifi", wifi ? "off" : "on"]) }

    Process {
        id: state
        running: true
        command: ["sh", "-c", "LC_ALL=C nmcli -t -f TYPE,STATE device; echo radio:$(LC_ALL=C nmcli radio wifi)"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n")
                net.ethernet = lines.some(l => l.startsWith("ethernet:connected"))
                net.wifi = lines.includes("radio:enabled")
            }
        }
    }
    Process { id: radio; onExited: net.refresh() }
    Process { // live updates on plug/unplug
        running: true
        command: ["nmcli", "monitor"]
        stdout: SplitParser { onRead: settle.restart() }
    }
    Timer { id: settle; interval: 300; onTriggered: net.refresh() }
}
