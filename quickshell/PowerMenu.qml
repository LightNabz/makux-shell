import Quickshell
import QtQuick
import QtQuick.Layouts

GridLayout {
    columns: 2
    rowSpacing: 10
    columnSpacing: 10
    function run(cmd) { Quickshell.execDetached(cmd) }
    component Cell: PowerTile { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
    Cell { icon: "\uf023"; label: "Lock"; note: "click"; onConfirmed: run(["hyprlock"]) }
    Cell { icon: "\uf186"; label: "Suspend"; note: "click"; onConfirmed: run(["systemctl", "suspend"]) }
    Cell { icon: "\uf021"; label: "Restart"; note: "press and hold"; hold: true; onConfirmed: run(["systemctl", "reboot"]) }
    Cell { icon: "\uf011"; label: "Shut down"; note: "press and hold"; hold: true; onConfirmed: run(["systemctl", "poweroff"]) }
}
