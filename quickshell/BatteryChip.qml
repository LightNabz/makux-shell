import QtQuick
import Quickshell.Services.UPower

// laptop battery in the bar, hides itself on machines without one
Item {
    id: chip
    readonly property var device: UPower.displayDevice
    readonly property bool shown: device?.isLaptopBattery ?? false
    // from watt-hours, so it's a plain 0..1
    readonly property real level: device && device.energyCapacity > 0 ? Math.min(1, device.energy / device.energyCapacity) : 0
    readonly property bool plugged: !UPower.onBattery
    readonly property bool low: !plugged && level <= 0.2
    readonly property string style: Theme.prefs.batStyle
    readonly property var icons: ["\uf244", "\uf243", "\uf242", "\uf241", "\uf240"] // empty to full

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight

    Txt {
        id: label
        // the bolt takes the battery's place instead of sitting next to it.
        // "icon only" keeps the battery (it's the only level readout) and tints it
        text: (chip.plugged && chip.style !== "none" ? "\uf0e7" : chip.icons[Math.round(chip.level * 4)])
              + (chip.style === "number" ? "  " + Math.round(chip.level * 100) + "%" : "")
        color: chip.low ? "#d9705f" : chip.plugged && chip.style === "none" ? Theme.accent : Theme.cream
    }
    Rectangle { // "line": level under the icon, no extra width
        visible: chip.style === "line"
        anchors { top: label.bottom; topMargin: 1; horizontalCenter: label.horizontalCenter }
        width: 16; height: 3; radius: 1.5
        color: Theme.raised
        Rectangle {
            width: parent.width * Math.max(0, chip.level)
            height: parent.height; radius: 1.5
            color: chip.low ? "#d9705f" : Theme.accent
        }
    }
}
