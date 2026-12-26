import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

// Wi-Fi and Bluetooth pickers
ColumnLayout {
    id: view
    property bool active: false // only scan while on screen
    property string tab: "wifi"
    property var networks: []
    property var known: []
    property string asking: "" // SSID waiting for a password
    property string status: ""
    readonly property var bt: Bluetooth.defaultAdapter
    spacing: 10

    function scan() { if (!list.running) list.running = true; saved.running = true }
    function join(ssid, password, secure) {
        if (connector.running) return
        connector.ssid = ssid
        connector.secure = secure
        connector.password = password
        connector.wasKnown = known.includes(ssid)
        status = "Connecting to " + ssid + "…"
        connector.command = (password ? ["nmcli", "--ask"] : ["nmcli"]).concat(["device", "wifi", "connect", ssid])
        connector.running = true
    }
    function pickNetwork(n) {
        if (n.used) return
        if (n.secure && !known.includes(n.ssid)) { asking = n.ssid; status = "" }
        else join(n.ssid, "", n.secure)
    }

    onActiveChanged: { asking = ""; status = "" }

    // same fade and rise as Page: the whole view on opening, only the list on a tab switch
    transform: Translate { id: shift }
    onVisibleChanged: if (visible) enter.restart()
    onTabChanged: if (visible) (tab === "wifi" ? wifiEnter : btEnter).restart()
    component Enter: ParallelAnimation {
        id: anim
        property Item item
        property Translate offset
        NumberAnimation { target: anim.item; property: "opacity"; from: 0; to: 1; duration: Theme.slow }
        NumberAnimation { target: anim.offset; property: "y"; from: 18; to: 0; duration: Theme.slow; easing.type: Easing.OutCubic }
    }
    Enter { id: enter; item: view; offset: shift }
    Enter { id: wifiEnter; item: wifiList; offset: wifiShift }
    Enter { id: btEnter; item: btList; offset: btShift }
    Binding {
        when: view.bt !== null && view.bt.enabled
        target: view.bt; property: "discovering"
        value: view.active && view.tab === "bt"
    }
    Timer { interval: 5000; repeat: true; triggeredOnStart: true; running: view.active && view.tab === "wifi"; onTriggered: view.scan() }

    Process {
        id: list
        command: ["sh", "-c", "LC_ALL=C nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {}
                for (const line of text.split("\n")) {
                    const f = line.split(":")
                    const ssid = f.slice(3).join(":").replace(/\\(.)/g, "$1")
                    if (!ssid) continue
                    const n = { ssid: ssid, used: f[0] === "*", signal: Number(f[1]), secure: f[2] !== "" }
                    const old = found[ssid]
                    if (!old || n.used || (!old.used && n.signal > old.signal)) found[ssid] = n
                }
                view.networks = Object.values(found).sort((a, b) => b.used - a.used || b.signal - a.signal)
            }
        }
    }
    Process {
        id: saved
        command: ["nmcli", "-g", "NAME", "connection", "show"]
        stdout: StdioCollector { onStreamFinished: view.known = text.split("\n").filter(l => l).map(l => l.replace(/\\(.)/g, "$1")) }
    }
    function forget(ssid) {
        if (forgetter.running || connector.running) return
        forgetter.ssid = ssid
        asking = ""
        forgetter.exec(["nmcli", "connection", "delete", "id", ssid])
    }
    Process {
        id: forgetter
        property string ssid
        onExited: code => {
            view.status = code === 0 ? "Forgot " + ssid : "Couldn’t forget " + ssid
            view.scan()
            Net.refresh()
        }
    }
    Process {
        id: connector
        property string ssid
        property string password
        property bool wasKnown
        property bool secure
        stdinEnabled: true
        environment: ({ LC_ALL: "C" }) // the errors are matched in English
        stderr: StdioCollector { id: connectError }
        onStarted: if (password) write(password + "\n") // keeps it out of the process list
        onExited: code => {
            password = ""
            if (code === 0) { view.status = "Connected to " + ssid; view.asking = "" }
            else {
                const error = connectError.text
                const badPassword = secure && /secrets were required|802-11-wireless-security\.psk/i.test(error)
                view.status = badPassword ? "Wrong password, try again"
                    : code === 10 || /no network with ssid/i.test(error) ? "Network not found. Out of range?"
                    : code === 3 || /timeout/i.test(error) ? "Timed out. Is the signal weak?"
                    : /ip.configuration/i.test(error) ? "No IP address from the router"
                    : /not authorized|insufficient privileges/i.test(error) ? "Not allowed to change networks"
                    : "Couldn’t connect to " + ssid
                // don't keep a profile with a wrong password
                if (!wasKnown) Quickshell.execDetached(["nmcli", "connection", "delete", "id", ssid])
                view.asking = badPassword ? ssid : ""
            }
            view.scan()
            Net.refresh()
        }
    }

    Tabs {
        options: [{ label: "Wi-Fi", value: "wifi", icon: "\uf1eb" }, { label: "Bluetooth", value: "bt", icon: "\uf293" }]
        value: view.tab
        onPicked: v => view.tab = v
    }
    RowLayout {
        Txt {
            Layout.fillWidth: true
            text: view.tab === "wifi" ? (view.status || (Net.wifi ? "Networks" : "Wi-Fi is off"))
                : !view.bt ? "No Bluetooth adapter" : view.bt.enabled ? "Devices (searching…)" : "Bluetooth is off"
            color: Theme.muted
        }
        Tile {
            implicitWidth: 40; implicitHeight: 30; icon: "\uf011"
            active: view.tab === "wifi" ? Net.wifi : (view.bt?.enabled ?? false)
            onClicked: {
                if (view.tab === "wifi") Net.toggleWifi()
                else if (view.bt) view.bt.enabled = !view.bt.enabled
            }
        }
    }

    Rectangle { // password prompt
        visible: view.tab === "wifi" && view.asking !== ""
        Layout.fillWidth: true
        implicitHeight: 62
        radius: Theme.radius + 2
        color: Theme.raised
        onVisibleChanged: { secret.text = ""; if (visible) secret.forceActiveFocus() }
        Txt { x: 12; y: 8; width: parent.width - 24; text: "Password for " + view.asking; color: Theme.accent; font.pixelSize: 11 }
        TextInput {
            id: secret
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12; bottomMargin: 10 }
            echoMode: TextInput.Password
            clip: true
            color: Theme.cream
            font.family: Theme.font
            onAccepted: if (text) view.join(view.asking, text, true)
            Keys.onEscapePressed: view.asking = ""
        }
    }

    ListView {
        id: wifiList
        transform: Translate { id: wifiShift }
        visible: view.tab === "wifi"
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 6
        model: Net.wifi ? view.networks : []
        delegate: Rectangle {
            id: row
            required property var modelData
            width: wifiList.width
            height: 40
            radius: Theme.radius + 2
            color: modelData.used ? Theme.cream : Theme.surface
            readonly property color ink: modelData.used ? Theme.ink : Theme.cream
            Txt { x: 12; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 130; text: row.modelData.ssid; color: row.ink }
            MouseArea { anchors.fill: parent; onClicked: view.pickNetwork(row.modelData) }
            Row { // after the row's MouseArea, so the bin gets its own clicks
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 10
                Txt {
                    text: (row.modelData.secure ? "\uf023  " : "") + row.modelData.signal + "%"
                    color: row.ink
                }
                Txt {
                    visible: view.known.includes(row.modelData.ssid)
                    text: "\uf1f8"; color: row.ink
                    MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: view.forget(row.modelData.ssid) }
                }
            }
        }
    }

    ListView {
        id: btList
        transform: Translate { id: btShift }
        visible: view.tab === "bt"
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 6
        model: view.bt?.enabled
            ? [...view.bt.devices.values].filter(d => d.name).sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
            : []
        delegate: Rectangle {
            id: dev
            required property var modelData
            property bool wanted: false // connect once pairing finishes
            width: btList.width
            height: 40
            radius: Theme.radius + 2
            color: modelData.connected ? Theme.cream : Theme.surface
            readonly property color ink: modelData.connected ? Theme.ink : Theme.cream
            Connections {
                target: dev.modelData
                function onPairedChanged() {
                    if (dev.wanted && dev.modelData.paired) { dev.modelData.trusted = true; dev.modelData.connect() }
                }
            }
            Txt { x: 12; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 150; text: dev.modelData.name; color: dev.ink }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    const d = dev.modelData
                    if (d.connected) d.disconnect()
                    else if (d.paired) d.connect()
                    else { dev.wanted = true; d.pair() }
                }
            }
            Row {
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 10
                Txt {
                    text: dev.modelData.connected ? (dev.modelData.batteryAvailable ? Math.round(dev.modelData.battery * 100) + "%" : "Connected")
                        : dev.modelData.pairing ? "Pairing…" : dev.modelData.paired ? "Paired" : "Pair"
                    color: dev.ink; font.pixelSize: 11
                }
                Txt {
                    visible: dev.modelData.paired
                    text: "\uf1f8"; color: dev.ink
                    MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: dev.modelData.forget() }
                }
            }
        }
    }
}
