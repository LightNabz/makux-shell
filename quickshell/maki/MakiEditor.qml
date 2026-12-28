import qs
import qs.maki
import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    visible: Maki.editing
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Qt.alpha(Theme.bg, 0.6)
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Maki.editing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "qs-maki-editor"
    Component.onCompleted: form.refresh()

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Maki.editing = false
        MouseArea { anchors.fill: parent; onClicked: Maki.editing = false }
        MouseArea { anchors.fill: form } // clicks inside don't close it
        MakiForm {
            id: form
            anchors.centerIn: parent
        }
    }
}
