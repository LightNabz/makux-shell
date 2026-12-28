//@ pragma Env QT_QPA_PLATFORMTHEME=qt5ct
//@ pragma UseQApplication
// ^ needed for tray icons to open their native right-click menus
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

ShellRoot {
    id: root
    property bool barShown: true
    property bool peek: false
    GlobalShortcut {
        name: "peek"
        onPressed: { root.peek = true; peekLimit.restart() }
        onReleased: root.peek = false
    }
    Timer { id: peekLimit; interval: 8000; onTriggered: root.peek = false } // in case a release gets lost
    function focusedScreen() {
        return Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    }
    function toggleCenter(screen) {
        if (!panelCenter.open) panelCenter.screen = screen
        panelCenter.open = !panelCenter.open
    }

    // clipboard history, owned by the shell so it can't be forgotten
    Process { running: true; command: ["wl-paste", "--type", "text", "--watch", "cliphist", "store"] }
    Process { running: true; command: ["wl-paste", "--type", "image", "--watch", "cliphist", "store"] }

    // idle daemon; the pause lets Rice write its config on a first run
    Process { running: true; command: ["sh", "-c", "sleep 3; pgrep -x hypridle >/dev/null || exec hypridle"] }

    Variants {
        model: Quickshell.screens
        Wallpaper { required property var modelData; screen: modelData }
    }
    Variants {
        id: bars
        model: Quickshell.screens
        Bar {
            required property var modelData
            screen: modelData
            visible: root.barShown
            peek: root.peek
            centerOpen: panelCenter.open && panelCenter.screen === modelData
            onCenterRequested: root.toggleCenter(modelData)
            onCalendarRequested: x => calendar.toggle(modelData, x)
            onHistoryRequested: root.showHistory(modelData)
        }
    }

    Calendar { id: calendar; bars: bars.instances }
    function showHistory(screen) {
        if (panelCenter.open && panelCenter.history) { panelCenter.open = false; return }
        if (!panelCenter.open) toggleCenter(screen) // opening resets the views, so set them after
        panelCenter.settings = false
        panelCenter.power = false
        panelCenter.page = ""
        panelCenter.history = true
        History.unread = 0
    }

    ControlCenter {
        id: panelCenter
        bars: bars.instances
        onClipboardRequested: { open = false; clipDelay.restart() }
    }
    // let the menu close and release its focus grab before the picker takes one
    Timer {
        id: clipDelay
        interval: 300
        onTriggered: picker.show("clip", root.focusedScreen())
    }
    function runAction(name) {
        if (name === "settings" || name === "power") {
            if (!panelCenter.open) toggleCenter(focusedScreen())
            panelCenter.settings = name === "settings"
            panelCenter.power = name === "power"
            panelCenter.history = false
            panelCenter.page = ""
        } else if (name === "emoji") picker.show("emoji", focusedScreen())
        else if (name === "clip") picker.show("clip", focusedScreen())
        else if (name === "lock") Quickshell.execDetached(["hyprlock"])
        else if (name === "suspend") Quickshell.execDetached(["systemctl", "suspend"])
        else if (name === "shot") Capture.shot(false)
        else if (name === "widgets") WidgetStore.editing = true
        else if (name === "maki") Maki.test()
        else if (name === "makiEdit") Maki.editing = true
        else if (name === "dnd") Theme.prefs.dnd = !Theme.prefs.dnd
    }
    Launcher { id: picker; onAction: name => root.runAction(name) }
    Notifications {}
    MakiPopup {}
    MakiEditor {}
    Connections {
        target: Maki
        function onEditingChanged() { if (Maki.editing) panelCenter.open = false }
    }
    Rice {}
    Variants {
        model: Quickshell.screens
        Widgets { required property var modelData; screen: modelData }
    }
    Connections { // get the menu out of the way while arranging
        target: WidgetStore
        function onEditingChanged() { if (WidgetStore.editing) panelCenter.open = false }
    }

    IpcHandler {
        target: "shell"
        function widgets(): void { WidgetStore.editing = !WidgetStore.editing }
        function bar(): void { root.barShown = !root.barShown }
        function center(): void { root.toggleCenter(root.focusedScreen()) }
        function launcher(): void { picker.show("apps", root.focusedScreen()) }
        function brightnessUp(): void { Brightness.step(0.05) }
        function brightnessDown(): void { Brightness.step(-0.05) }
        function dim(on: bool): void { Brightness.dim(on) }
        function coffee(): void { Coffee.on = !Coffee.on }
        function screenshot(): void { Capture.shot(false) }
        function screenshotFull(): void { Capture.shot(true) }
        function record(): void { Capture.record(true) }
        function nightLight(): void { Theme.prefs.nightLight = !Theme.prefs.nightLight }
        function emoji(): void { picker.show("emoji", root.focusedScreen()) }
        function clipboard(): void { picker.show("clip", root.focusedScreen()) }
    }
}
