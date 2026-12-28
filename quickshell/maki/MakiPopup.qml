import qs
import qs.maki
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick

// sits above windows but never takes the keyboard
PanelWindow {
    id: popup
    visible: Maki.current !== null
    anchors { right: true; bottom: true }
    margins { right: 16; bottom: 16 }
    exclusiveZone: 0
    implicitWidth: scene.width
    implicitHeight: scene.height
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "qs-maki"
    Component.onCompleted: screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

    MakiBox { id: scene; message: Maki.current }
}
