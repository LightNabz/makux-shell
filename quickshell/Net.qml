pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: net
    property bool ethernet: false
    property bool wifi: false
    readonly property string icon: ethernet ? "\udb80\ude00" : "\uf1eb" // ethernet : wifi

    property var details: ["Network", "Checking..."]
    function describe() { info.running = true }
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
    Process { // only runs when the bar asks for details
        id: info
        command: ["sh", "-c", "export LC_ALL=C; nmcli -t -f DEVICE,TYPE,STATE device | awk -F: '($2==\"ethernet\"||$2==\"wifi\") && $3 ~ /^connected/ {print $1\" \"$2}' | while read -r d t; do s=''; [ \"$t\" = wifi ] && s=$(nmcli -t -f IN-USE,SIGNAL device wifi list ifname \"$d\" --rescan no | awk -F: '$1==\"*\"{print $2}'); printf '%s|%s|%s|%s|%s\\n' \"$d\" \"$t\" \"$(nmcli -g GENERAL.CONNECTION device show \"$d\" </dev/null)\" \"$(nmcli -g IP4.ADDRESS device show \"$d\" </dev/null | head -n1)\" \"$s\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const line of text.trim().split("\n").filter(l => l)) {
                    const [dev, type, name, ip, signal] = line.split("|")
                    out.push(type === "wifi" ? "Wi-Fi" : "Ethernet", name, "IP " + (ip || "none").split("/")[0],
                             (signal ? "Signal " + signal + "%  on " : "Device ") + dev)
                }
                net.details = out.length ? out : ["Network", "Not connected"]
            }
        }
    }
    Process { // live updates on plug/unplug
        running: true
        command: ["nmcli", "monitor"]
        stdout: SplitParser { onRead: settle.restart() }
    }
    Timer { id: settle; interval: 300; onTriggered: net.refresh() }
}
