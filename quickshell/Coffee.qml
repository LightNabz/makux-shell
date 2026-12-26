pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// stay awake: while on, hypridle sees the idle inhibitor and does nothing
Singleton {
    id: coffee
    property bool on: false // off again after a restart, on purpose
    Process {
        running: coffee.on
        command: ["systemd-inhibit", "--what=idle", "--who=nabz-rice", "--why=Coffee mode", "sleep", "infinity"]
    }
}
