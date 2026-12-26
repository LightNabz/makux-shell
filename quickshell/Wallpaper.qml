import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "qs-wallpaper"
    color: Theme.bg

    // crossfade: the old picture stays underneath while the new one fades in
    readonly property string path: Theme.wallpaper
    onPathChanged: {
        under.source = over.source
        over.opacity = 0
        over.source = "file://" + path
        cross.restart()
    }
    Component.onCompleted: over.source = "file://" + path
    Image { id: under; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; smooth: !Theme.prefs.crisp }
    Image { id: over; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; smooth: !Theme.prefs.crisp }
    NumberAnimation { id: cross; target: over; property: "opacity"; to: 1; duration: 600; easing.type: Easing.InOutQuad }
}
