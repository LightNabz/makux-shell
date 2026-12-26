import Quickshell
import QtQuick

// pushes the shell's palette out to the rest of the desktop
Scope {
    id: rice
    readonly property var args: ["" + Theme.accent, "" + Theme.bg, "" + Theme.surface, "" + Theme.raised,
        "" + Theme.cream, "" + Theme.muted, String(Theme.radius), Theme.wallpaper,
        Theme.prefs.clock24 ? "%H:%M" : "%I:%M %p"]
    onArgsChanged: debounce.restart()
    Component.onCompleted: debounce.restart()
    Timer { // waits out the accent fade and slider drags
        id: debounce
        interval: 700
        onTriggered: Quickshell.execDetached(["sh", Quickshell.shellPath("rice/apply.sh"), ...rice.args])
    }
}
