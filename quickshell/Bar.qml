import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: bar
    signal centerRequested()
    signal calendarRequested(real x)
    signal historyRequested()
    property bool centerOpen: false
    property bool peek: false // Ctrl+Super held
    readonly property int lift: 28 // headroom above the bar for the workspace capsule

    readonly property int wsSlots: Theme.prefs.wsCount // most workspaces shown at once
    readonly property bool numbers: Theme.prefs.wsStyle === "numbers"
    readonly property var monitor: Hyprland.monitorFor(screen)
    // past the last dot the row turns a page: 1-5, then 6-10, ...
    readonly property int wsFirst: Math.floor((Math.max(1, monitor?.activeWorkspace?.id ?? 1) - 1) / wsSlots) * wsSlots
    readonly property var player: Media.current

    anchors { top: Theme.barTop; bottom: !Theme.barTop; left: true; right: true }
    margins {
        left: Theme.barInset; right: Theme.barInset
        top: Theme.barTop ? Theme.barGap : 0
        bottom: Theme.barTop ? 0 : Theme.barGap
    }
    implicitHeight: Theme.barHeight + lift
    exclusiveZone: Theme.barHeight // windows only make room for the bar itself
    mask: Theme.barIslands ? pillMask : bodyMask // clicks pass through empty space
    Region { id: bodyMask; item: body }
    Region {
        id: pillMask
        Region { item: leftPill }
        Region { item: centerPill }
        Region { item: rightPill }
    }
    color: "transparent"
    WlrLayershell.namespace: "qs-bar"

    // island: clock alone, compact around the clock, or expanded with the track
    // only something that has played, so an untouched player doesn’t appear
    readonly property var source: Media.recent.includes(Media.current) ? Media.current : null

    property string mTitle: "" // cached, so it lingers after a player stops or closes
    property string mArtist: ""
    property string mArt: ""
    property bool mPlaying: false
    property bool alive: false
    property bool hovering: false // set by the island

    // info card for the battery and network icons
    property Item tipHover: null
    property Item tipPin: null
    readonly property Item tipItem: tipPin ?? tipHover
    property real tipX: 0
    onTipItemChanged: {
        if (!tipItem) return
        tipX = tipItem.mapToItem(null, tipItem.width / 2, 0).x
        if (tipItem.kind === "network") Net.describe()
    }
    function span(seconds) { return Math.floor(seconds / 3600) + "h " + Math.floor(seconds % 3600 / 60) + "m" }
    readonly property bool media: alive && Theme.prefs.barMedia
    readonly property bool expanded: media && (peekTrack.running || hovering)

    readonly property string liveKey: source ? [source.trackTitle, source.trackArtist, source.trackArtUrl, source.isPlaying].join("\n") : ""
    onLiveKeyChanged: settle.restart()
    Component.onCompleted: settle.restart()

    function sync() {
        const p = source
        if (!p || !p.trackTitle) { mPlaying = false }
        else {
            const fresh = p.trackTitle !== mTitle || !alive
            mTitle = p.trackTitle
            mArtist = p.trackArtist ?? ""
            mArt = p.trackArtUrl ?? ""
            mPlaying = p.isPlaying
            if (mPlaying) {
                alive = true
                if (fresh) peekTrack.restart()
            }
        }
        if (mPlaying) linger.stop()
        else if (alive && !linger.running) linger.start()
    }
    // rides out the brief stop/empty states between tracks and on seeking
    Timer { id: settle; interval: 350; onTriggered: bar.sync() }
    Timer { id: peekTrack; interval: 3500 } // how long a new track stays expanded
    Timer { id: linger; interval: 60000; onTriggered: bar.alive = false } // paused this long: just the clock

    // volume / brightness pop-up, shown in the island
    readonly property var sink: Pipewire.defaultAudioSink
    property string osdKind: "volume"
    readonly property bool osd: osdTimer.running && !centerOpen // the menu has its own sliders
    readonly property real osdValue: osdKind === "volume" ? (sink?.audio?.volume ?? 0) : Brightness.level
    readonly property bool muted: osdKind === "volume" && (sink?.audio?.muted ?? false)
    function showOsd(kind) { osdKind = kind; osdTimer.restart() }
    readonly property var mic: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [bar.sink, bar.mic] }
    Timer { id: osdTimer; interval: 1600 }
    Timer { id: arm; interval: 1500; running: true } // ignore values arriving at startup or device switch
    onSinkChanged: arm.restart()
    Connections {
        target: bar.sink?.audio ?? null
        function onVolumeChanged() { if (!arm.running) bar.showOsd("volume") }
        function onMutedChanged() { if (!arm.running) bar.showOsd("volume") }
    }
    Connections {
        target: Brightness
        function onStepped() { bar.showOsd("brightness") }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // every module reports "shown" so empty ones take no space
    readonly property var modules: ({ workspaces: cWorkspaces, island: cIsland, media: cMedia,
        tray: cTray, status: cStatus, network: cNetwork, sticker: cSticker, audio: cAudio, mic: cMic, bell: cBell, battery: cBattery, center: cCenter })

    component Section: Rectangle {
        id: section
        property var names: []
        property var registry: ({})
        width: row.width > 0 ? row.width + (Theme.barIslands ? 24 : 0) : 0
        height: Theme.barHeight
        radius: Theme.radius + 6
        color: Theme.barIslands ? Theme.bg : "transparent"
        Row {
            id: row
            anchors.centerIn: parent
            height: parent.height
            spacing: 14
            Repeater {
                model: section.names
                Loader {
                    required property string modelData
                    anchors.verticalCenter: parent.verticalCenter
                    sourceComponent: section.registry[modelData.startsWith("sticker:") ? "sticker" : modelData] ?? null
                    onLoaded: if (modelData.startsWith("sticker:")) item.key = modelData
                    visible: item?.shown ?? false
                }
            }
        }
    }

    BarTip {
        visible: bar.tipItem !== null
        rows: bar.tipItem?.rows ?? []
        onClosed: { bar.tipPin = null; bar.tipHover = null }
        anchor {
            window: bar
            rect.x: bar.tipX
            rect.y: Theme.barTop ? body.y + body.height + 8 : body.y - 8
            rect.width: 1
            rect.height: 1
            edges: Theme.barTop ? Edges.Bottom : Edges.Top
            gravity: Theme.barTop ? Edges.Bottom : Edges.Top
        }
    }

    Rectangle {
        id: body
        anchors { left: parent.left; right: parent.right }
        y: Theme.barTop ? 0 : bar.lift // the headroom is on the far side from the screen edge
        height: Theme.barHeight
        color: Theme.barIslands ? "transparent" : Theme.bg
        readonly property int round: Theme.barStyle === "attached" ? 10 : Theme.radius + 6
        readonly property bool floating: Theme.barStyle !== "attached"
        topLeftRadius: floating || !Theme.barTop ? round : 0
        topRightRadius: topLeftRadius
        bottomLeftRadius: floating || Theme.barTop ? round : 0
        bottomRightRadius: bottomLeftRadius

        Section {
            id: leftPill
            names: Theme.prefs.barLeft
            registry: bar.modules
            anchors { left: parent.left; leftMargin: Theme.barIslands ? 0 : 14 }
        }
        Section {
            id: centerPill
            names: Theme.prefs.barCenter
            registry: bar.modules
            anchors.horizontalCenter: parent.horizontalCenter
        }
        Section {
            id: rightPill
            names: Theme.prefs.barRight
            registry: bar.modules
            anchors { right: parent.right; rightMargin: Theme.barIslands ? 0 : 14 }
        }
    }

    Component {
        id: cWorkspaces
        Row {
            readonly property bool shown: true
            spacing: 4
            Repeater {
                model: bar.wsSlots
                Rectangle {
                    required property int index
                    readonly property int ws: bar.wsFirst + index + 1
                    readonly property bool active: bar.monitor?.activeWorkspace?.id === ws
                    width: bar.numbers ? (active ? 28 : 18) : (active ? 20 : 9)
                    height: bar.numbers ? 18 : 9
                    radius: height / 2
                    color: active ? Theme.cream : bar.numbers ? Theme.raised : Theme.muted
                    opacity: active || Hyprland.workspaces.values.some(w => w.id === ws) ? 1 : 0.4
                    Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    Txt {
                        anchors.centerIn: parent
                        visible: bar.numbers
                        text: parent.ws
                        font.pixelSize: 11
                        color: parent.active ? Theme.ink : Theme.cream
                    }
                    Rectangle { // grows up out of the active dot
                        id: capsule
                        readonly property bool up: bar.peek && parent.active
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: Theme.barTop ? 0 : parent.height - height // grows away from the edge
                        width: up ? 26 : parent.width
                        height: up ? 40 : parent.height
                        radius: Math.min(width, height) / 2
                        color: Theme.cream
                        visible: parent.active && height > parent.height + 0.5
                        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Behavior on height { NumberAnimation { duration: 300; easing.type: Easing.OutBack; easing.overshoot: 2 } }
                        Txt {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: Theme.barTop ? parent.height - height - 7 : 7
                            text: capsule.parent.ws
                            color: Theme.ink
                            font.bold: true
                            opacity: capsule.up ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: Theme.quick } }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        // Lua config wants a Lua dispatcher, not "workspace N"
                        onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + parent.ws + " })")
                    }
                }
            }
        }
    }
    Component {
        id: cIsland
        Rectangle {
            id: island
            readonly property bool shown: true
            width: bar.osd ? 260 : bar.expanded ? 340 : bar.media ? 168 : clockText.implicitWidth + 20
            height: Theme.barHeight - 6
            radius: height / 2
            color: Qt.alpha(Theme.raised, bar.media || bar.osd ? 1 : 0)
            clip: true
            Behavior on width { NumberAnimation { duration: 450; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }
            Behavior on color { ColorAnimation { duration: 300 } }
            HoverHandler { onHoveredChanged: bar.hovering = hovered }
            Component.onDestruction: bar.hovering = false

            ClippingRectangle {
                id: art
                x: 3; anchors.verticalCenter: parent.verticalCenter
                width: parent.height - 6; height: width; radius: width / 2
                color: Theme.accent
                opacity: bar.media && !bar.osd ? 1 : 0
                scale: bar.media ? 1 : 0.4
                Behavior on opacity { NumberAnimation { duration: 250 } }
                Behavior on scale { NumberAnimation { duration: 350; easing.type: Easing.OutBack } }
                Txt { anchors.centerIn: parent; text: "\uf001"; color: Theme.ink; font.pixelSize: 11 }
                Image { anchors.fill: parent; source: bar.mArt; mipmap: true; fillMode: Image.PreserveAspectCrop; asynchronous: true }
            }
            Txt {
                id: clockText
                anchors.centerIn: parent
                text: Qt.formatDateTime(clock.date, (Theme.prefs.barDate && !bar.media ? "ddd d MMM  " : "") + Theme.timeFormat)
                font.pixelSize: 15
                opacity: bar.expanded || bar.osd ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }
            Txt {
                anchors { left: art.right; leftMargin: 8; right: eq.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                text: bar.mTitle + (bar.mArtist ? "  ·  " + bar.mArtist : "")
                horizontalAlignment: Text.AlignHCenter
                opacity: bar.expanded && !bar.osd ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 250 } }
            }
            Row {
                id: eq
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                height: 12
                spacing: 2
                opacity: bar.media && !bar.osd ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 250 } }
                property real amp: bar.mPlaying ? 1 : 0 // bars settle flat on pause
                Behavior on amp { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                Repeater {
                    model: [260, 380, 310, 230]
                    Rectangle {
                        id: stick
                        required property int modelData
                        property real level: 0
                        anchors.bottom: parent.bottom
                        width: 3; radius: 1.5
                        height: 3 + 9 * level * eq.amp
                        color: Theme.accent
                        SequentialAnimation on level {
                            running: bar.media && eq.amp > 0
                            loops: Animation.Infinite
                            NumberAnimation { to: 1; duration: stick.modelData; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 0.1; duration: stick.modelData; easing.type: Easing.InOutSine }
                        }
                    }
                }
            }
            RowLayout { // pop-up contents
                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                spacing: 10
                opacity: bar.osd ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: 180 } }
                Txt {
                    Layout.preferredWidth: 16
                    text: bar.osdKind === "brightness" ? "\uf185" : bar.muted ? "\uf026" : "\uf028"
                    color: Theme.accent
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 6; radius: 3
                    color: Theme.bg
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, bar.osdValue))
                        height: parent.height; radius: 3
                        color: bar.muted ? Theme.muted : Theme.accent
                        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    }
                }
                Txt { Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight; text: Math.round(bar.osdValue * 100) + "%" }
            }
            MouseArea { // left: play/pause while media shows, else calendar. right: calendar
                anchors.fill: parent
                enabled: !bar.osd
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: e => {
                    if (bar.media && e.button === Qt.LeftButton) bar.source?.togglePlaying()
                    else bar.calendarRequested(island.mapToItem(null, island.width / 2, 0).x + Theme.barInset)
                }
            }
        }
    }
    Component {
        id: cMedia
        Txt {
            readonly property bool shown: bar.player !== null
            text: bar.player?.trackTitle ?? ""
            width: Math.min(implicitWidth, 300)
            opacity: bar.expanded || bar.osd ? 0 : 1 // the island is already showing it
            font.bold: true
        }
    }
    Component {
        id: cTray
        Row {
            readonly property bool shown: SystemTray.items.values.length > 0
            spacing: 14
            Repeater {
                model: SystemTray.items
                Image {
                    id: trayIcon
                    required property var modelData
                    source: modelData.icon
                    sourceSize { width: 16; height: 16 }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: e => {
                            const item = trayIcon.modelData
                            if (item.hasMenu && (e.button === Qt.RightButton || item.onlyMenu)) {
                                const p = trayIcon.mapToItem(null, 0, 0)
                                item.display(bar, p.x, Theme.barTop ? p.y + trayIcon.height : p.y)
                            } else item.activate()
                        }
                    }
                }
            }
        }
    }
    Component {
        id: cStatus
        Row {
            readonly property bool shown: Capture.recording || Coffee.on
            spacing: 14
            Txt { // recording; click to stop
                visible: Capture.recording
                text: "\uf111  " + Capture.clock
                color: "#d9705f"
                MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: Capture.stop() }
            }
            Txt { // coffee mode is on; click to turn off
                visible: Coffee.on
                text: "\uf0f4"
                color: Theme.accent
                MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: Coffee.on = false }
            }
        }
    }
    Component {
        id: cNetwork
        Txt {
            id: netIcon
            readonly property bool shown: true
            readonly property string kind: "network"
            readonly property var rows: Net.details
            text: Net.icon
            opacity: Net.ethernet || Net.wifi ? 1 : 0.4
            MouseArea {
                anchors.fill: parent; anchors.margins: -8
                hoverEnabled: true
                onEntered: bar.tipHover = netIcon
                onExited: if (bar.tipHover === netIcon) bar.tipHover = null
                cursorShape: Qt.PointingHandCursor
                onClicked: { // hover shows the info, click opens connection settings
                    bar.tipHover = null
                    bar.tipPin = null
                    Quickshell.execDetached(["kitty", "--class", "nmtui", "nmtui"])
                }
            }
        }
    }
    Component {
        id: cAudio
        AudioChip { node: bar.sink; icon: "\uf028"; mutedIcon: "\uf026" }
    }
    Component {
        id: cMic
        AudioChip { node: bar.mic; icon: "\uf130"; mutedIcon: "\uf131" }
    }
    Component {
        id: cBattery
        Item { // hides itself on machines without a laptop battery
            id: cell
            readonly property string kind: "battery"
            readonly property var rows: {
                const full = plugged && level >= 0.99
                const left = plugged ? device?.timeToFull ?? 0 : device?.timeToEmpty ?? 0
                const out = ["Battery " + Math.round(level * 100) + "%",
                             full ? "Fully charged" : plugged ? "Plugged in" : "On battery"]
                if (left > 0 && !full) out.push(bar.span(left) + (plugged ? " until full" : " left"))
                const watts = Math.abs(device?.changeRate ?? 0)
                if (watts > 0.1) out.push((plugged ? "Charging at " : "Drawing ") + watts.toFixed(1) + " W")
                return out
            }
            readonly property var device: UPower.displayDevice
            readonly property bool shown: device?.isLaptopBattery ?? false
            // from watt-hours, so it's a plain 0..1
            readonly property real level: device && device.energyCapacity > 0 ? Math.min(1, device.energy / device.energyCapacity) : 0
            readonly property bool plugged: !UPower.onBattery
            readonly property var icons: ["\uf244", "\uf243", "\uf242", "\uf241", "\uf240"] // empty to full
            readonly property color tint: !plugged && level <= 0.2 ? "#d9705f" : Theme.cream
            implicitWidth: label.implicitWidth
            implicitHeight: label.implicitHeight
            Txt { // the bolt takes the battery's place while plugged in
                id: label
                text: (parent.plugged ? "\uf0e7" : parent.icons[Math.round(parent.level * 4)])
                      + (Theme.prefs.batStyle === "number" ? "  " + Math.round(parent.level * 100) + "%" : "")
                color: parent.tint
            }
            Rectangle { // "line": level under the icon, no extra width
                visible: Theme.prefs.batStyle === "line"
                anchors { top: label.bottom; topMargin: 1; horizontalCenter: label.horizontalCenter }
                width: 16; height: 3; radius: 1.5
                color: Theme.raised
                Rectangle {
                    width: parent.width * parent.parent.level
                    height: parent.height; radius: 1.5
                    color: parent.parent.level <= 0.2 ? "#d9705f" : Theme.accent
                }
            }
            MouseArea {
                anchors.fill: parent; anchors.margins: -8
                hoverEnabled: true
                onEntered: bar.tipHover = cell
                onExited: if (bar.tipHover === cell) bar.tipHover = null
                onClicked: bar.tipPin = bar.tipPin === cell ? null : cell
            }
        }
    }
    Component {
        id: cBell
        Txt { // left: history, right: do not disturb
            readonly property bool shown: true
            text: (Theme.prefs.dnd ? "\uf1f6" : "\uf0f3") + (History.unread > 0 ? " " + History.unread : "")
            color: History.unread > 0 ? Theme.accent : Theme.cream
            MouseArea {
                anchors.fill: parent; anchors.margins: -6
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: e => e.button === Qt.RightButton ? Theme.prefs.dnd = !Theme.prefs.dnd : bar.historyRequested()
            }
        }
    }
    Component {
        id: cSticker
        AnimatedImage {
            property string key
            readonly property var info: Theme.prefs.stickers.find(s => s.id === key)
            readonly property bool shown: info !== undefined
            source: info ? "file://" + info.file : ""
            height: Theme.barHeight - 4
            width: implicitHeight > 0 ? Math.min(120, height * implicitWidth / implicitHeight) : height
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true // clean downscaling to bar size
            paused: info?.mode === "music" && !bar.mPlaying
            speed: info?.mode === "cpu" ? 0.4 + Cpu.load * 3 : 1
        }
    }
    Component {
        id: cCenter
        Txt {
            readonly property bool shown: true
            text: "\uf077"
            rotation: bar.centerOpen !== Theme.barTop ? 180 : 0 // points where the menu will go
            Behavior on rotation { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack } }
            MouseArea { anchors.fill: parent; anchors.margins: -8; onClicked: bar.centerRequested() }
        }
    }
}
