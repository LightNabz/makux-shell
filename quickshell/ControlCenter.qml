import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: panel
    property bool open: false
    property var bars: []
    property bool settings: false
    property bool power: false
    property bool history: false
    property string page: "" // "net", "capture" or "media"
    readonly property bool atHome: !settings && !power && !history && !page
    function openPage(name) { settings = false; power = false; history = false; page = name }
    property string uptime: ""
    signal clipboardRequested()

    readonly property var player: Media.current
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property string home: Quickshell.env("HOME")

    anchors { top: Theme.barTop; bottom: !Theme.barTop; right: true }
    margins {
        right: Theme.barInset + 29
        top: Theme.barTop ? Theme.barGap : 0
        bottom: Theme.barTop ? 0 : Theme.barGap
    }
    implicitWidth: 450
    implicitHeight: 560
    exclusiveZone: 0 // sits on top of the bar
    focusable: true
    color: "transparent"
    visible: open || sheet.reveal > 0 // stay mapped until fully down
    WlrLayershell.namespace: "qs-center"

    onOpenChanged: if (open) { Brightness.refresh(); settings = false; Net.refresh(); uptimeFile.reload(); power = false; history = false; page = "" }

    HyprlandFocusGrab {
        windows: [panel, ...panel.bars]
        active: panel.open
        onCleared: panel.open = false
    }
    PwObjectTracker { objects: [panel.sink, panel.source] }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: {
            const s = parseFloat(text())
            panel.uptime = Math.floor(s / 3600) + "h " + Math.floor(s % 3600 / 60) + "m"
        }
    }
    Timer {
        interval: 1000; repeat: true; running: panel.open
        onTriggered: panel.player?.positionChanged()
    }

    function fmt(s) { return Math.floor(s / 60) + ":" + String(Math.floor(s % 60)).padStart(2, "0") }

    component SliderRow: RowLayout {
        id: sliderRow
        property string icon
        property real value: 0
        signal moved(real p)
        signal iconClicked()
        spacing: 10
        Txt {
            text: sliderRow.icon
            font.pixelSize: 16
            horizontalAlignment: Text.AlignHCenter
            Layout.preferredWidth: 22
            MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: sliderRow.iconClicked() }
        }
        Track { Layout.fillWidth: true; position: sliderRow.value; onMoved: p => sliderRow.moved(p) }
        Txt { text: Math.round(sliderRow.value * 100) + "%"; color: Theme.muted; Layout.preferredWidth: 36; horizontalAlignment: Text.AlignRight }
    }

    component HeaderButton: Tile { implicitWidth: 32; implicitHeight: 32 }

    Rectangle {
        width: parent.width
        height: parent.height
        id: sheet
        property real reveal: 0 // 0 = hidden, 1 = fully up
        y: (Theme.barTop ? -1 : 1) * (1 - reveal) * height // slides out of the bar's edge
        states: State {
            name: "open"
            when: panel.open
            PropertyChanges { sheet.reveal: 1 }
        }
        transitions: [
            Transition {
                to: "open"
                NumberAnimation { property: "reveal"; duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.05, 0.7, 0.1, 1, 1, 1] }
            },
            Transition {
                from: "open"
                NumberAnimation { property: "reveal"; duration: 280; easing.type: Easing.InOutCubic }
            }
        ]
        color: Theme.bg
        topLeftRadius: Theme.barTop && !Theme.barGap ? 0 : 10
        topRightRadius: topLeftRadius
        bottomLeftRadius: Theme.barTop || Theme.barGap ? 10 : 0
        bottomRightRadius: bottomLeftRadius
        focus: true
        Keys.onEscapePressed: panel.open = false

        ColumnLayout {
            anchors { fill: parent; margins: 14 }
            spacing: 12

            RowLayout {
                spacing: 8
                Txt { text: panel.page === "net" ? "Connections" : panel.page === "capture" ? "Capture" : panel.page === "media" ? "Media" : panel.history ? "Notifications" : panel.power ? "Session" : panel.settings ? "Settings" : "Home"; font.pixelSize: 16; font.bold: true; Layout.fillWidth: true }
                HeaderButton { visible: panel.page !== ""; icon: "\uf060"; onClicked: panel.page = "" }
                HeaderButton { icon: "\uf186"; active: Theme.prefs.nightLight; onClicked: Theme.prefs.nightLight = !Theme.prefs.nightLight }
                HeaderButton { icon: "\uf0f4"; active: Coffee.on; onClicked: Coffee.on = !Coffee.on }
                HeaderButton {
                    icon: "\uf0f3"
                    active: panel.history
                    onClicked: { panel.page = ""; panel.history = !panel.history; panel.settings = false; panel.power = false; History.unread = 0 }
                    Rectangle { // unread dot
                        visible: History.unread > 0 && !panel.history
                        anchors { top: parent.top; right: parent.right; margins: 3 }
                        width: 7; height: 7; radius: 4; color: Theme.accent
                    }
                }
                HeaderButton {
                    icon: "\uf013"
                    active: panel.settings
                    onClicked: { panel.page = ""; panel.settings = panel.power || panel.history || !panel.settings; panel.power = false; panel.history = false }
                }
                HeaderButton { icon: "\uf011"; active: panel.power; onClicked: { panel.page = ""; panel.power = !panel.power; panel.history = false } }
                HeaderButton { icon: "\uf00d"; onClicked: panel.open = false }
            }

            NetView {
                id: netView
                visible: panel.page === "net"
                active: panel.open && visible
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            MediaView {
                visible: panel.page === "media"
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            CaptureView {
                visible: panel.page === "capture"
                Layout.fillWidth: true
                Layout.fillHeight: true
                onDone: panel.open = false
            }

            HistoryView {
                visible: panel.history
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            PowerMenu {
                visible: panel.power
                Layout.fillWidth: true
                Layout.fillHeight: true
                opacity: visible ? 1 : 0
                scale: visible ? 1 : 0.94
                Behavior on opacity { NumberAnimation { duration: Theme.slow } }
                Behavior on scale { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack } }
            }

            SettingsView {
                visible: panel.settings && !panel.power
                active: panel.open && visible
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            ClippingRectangle {
                visible: panel.atHome
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Theme.radius + 2
                color: Theme.surface
                Image {
                    anchors.fill: parent
                    source: "file://" + Theme.wallpaper
                    fillMode: Image.PreserveAspectCrop
                    smooth: false
                    opacity: 0.45
                }
                Row {
                    anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                    spacing: 14
                    Avatar {}
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4
                        Txt { width: 240; text: Theme.prefs.name || Quickshell.env("USER") + "@nabz-arch"; font.bold: true }
                        Txt { text: "Uptime " + panel.uptime }
                        Txt { width: 240; text: Theme.prefs.tagline || "Hyprland + Quickshell"; color: Theme.accent }
                    }
                }
            }

            Rectangle { // sliders
                visible: panel.atHome
                Layout.fillWidth: true
                Layout.preferredHeight: 76
                radius: Theme.radius + 2
                color: Theme.surface
                ColumnLayout {
                    anchors { fill: parent; margins: 12 }
                    spacing: 8
                    SliderRow {
                        icon: panel.sink?.audio?.muted ? "\uf026" : "\uf028"
                        value: panel.sink?.audio?.volume ?? 0
                        onMoved: p => { if (panel.sink?.audio) { panel.sink.audio.volume = p; panel.sink.audio.muted = false } }
                        onIconClicked: if (panel.sink?.audio) panel.sink.audio.muted = !panel.sink.audio.muted
                    }
                    SliderRow {
                        icon: "\uf185"
                        value: Brightness.level
                        onMoved: p => Brightness.set(p)
                    }
                }
            }

            RowLayout {
                visible: panel.atHome
                spacing: 12
                Layout.fillHeight: false

                ColumnLayout {
                    spacing: 12
                    Rectangle { // media
                        Layout.preferredWidth: 256
                        Layout.preferredHeight: 108
                        radius: Theme.radius + 2
                        color: Theme.surface
                        Row {
                            anchors { fill: parent; margins: 12 }
                            spacing: 10
                            ClippingRectangle {
                                width: 84; height: 84; radius: Theme.radius
                                color: Theme.raised
                                Image {
                                    anchors.fill: parent
                                    source: panel.player?.trackArtUrl ?? ""
                                    mipmap: true
                                    fillMode: Image.PreserveAspectCrop
                                }
                            }
                            Column {
                                width: 138
                                spacing: 4
                                Item {
                                    width: parent.width; height: songTitle.height
                                    Txt { id: songTitle; width: parent.width - (more.visible ? more.width + 6 : 0); text: panel.player?.trackTitle || "Nothing playing" }
                                    Txt {
                                        id: more
                                        visible: Media.players.length > 1
                                        anchors.right: parent.right
                                        text: "+" + (Media.players.length - 1) + "  \uf054"; color: Theme.accent
                                        MouseArea { anchors.fill: parent; anchors.margins: -8; onClicked: panel.openPage("media") }
                                    }
                                }
                                Txt { width: parent.width; text: panel.player?.trackArtist ?? ""; color: Theme.muted }
                                Txt {
                                    text: panel.player ? panel.fmt(panel.player.position) + " / " + panel.fmt(panel.player.length) : ""
                                    font.pixelSize: 11
                                }
                                Row {
                                    spacing: 22
                                    Repeater {
                                        model: ["\uf048", panel.player?.isPlaying ? "\uf04c" : "\uf04b", "\uf051"]
                                        Txt {
                                            required property string modelData
                                            required property int index
                                            text: modelData
                                            MouseArea {
                                                anchors.fill: parent
                                                anchors.margins: -6
                                                onClicked: {
                                                    const p = panel.player
                                                    if (!p) return
                                                    if (parent.index === 0) p.previous()
                                                    else if (parent.index === 1) p.togglePlaying()
                                                    else p.next()
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Rectangle { // clock + date
                        Layout.preferredWidth: 256
                        Layout.preferredHeight: 78
                        radius: Theme.radius + 2
                        color: Theme.surface
                        Row {
                            anchors.centerIn: parent
                            spacing: 18
                            Txt { text: Qt.formatDateTime(clock.date, Theme.timeFormat); font.pixelSize: 28; font.bold: true }
                            Txt { anchors.verticalCenter: parent.verticalCenter; text: Qt.formatDateTime(clock.date, "ddd, dd.MM.yyyy") }
                        }
                    }
                }

                GridLayout {
                    columns: 2
                    rowSpacing: 12
                    columnSpacing: 12
                    Tile { // network: ethernet wins, else wifi toggle
                        icon: Net.icon
                        active: Net.ethernet || Net.wifi
                        onClicked: { netView.tab = "wifi"; panel.openPage("net") }
                    }
                    Tile { // bluetooth
                        icon: "\uf293"
                        active: panel.bt?.enabled ?? false
                        onClicked: { netView.tab = "bt"; panel.openPage("net") }
                    }
                    Tile { // screenshot and recording
                        icon: "\uf030"
                        active: Capture.recording
                        onClicked: panel.openPage("capture")
                    }
                    Tile { icon: "\uf0ea"; onClicked: panel.clipboardRequested() }
                    Tile { // volume
                        readonly property bool muted: panel.sink?.audio?.muted ?? false
                        icon: muted ? "\uf026" : "\uf028"
                        active: !muted
                        onClicked: if (panel.sink?.audio) panel.sink.audio.muted = !muted
                    }
                    Tile { // mic
                        readonly property bool muted: panel.source?.audio?.muted ?? false
                        icon: muted ? "\uf131" : "\uf130"
                        active: !muted
                        onClicked: if (panel.source?.audio) panel.source.audio.muted = !muted
                    }
                }
            }
        }
    }
}
