import QtQuick

// one audio node in the bar: click mutes, scroll adjusts
Item {
    id: chip
    property var node
    property string icon
    property string mutedIcon
    readonly property bool shown: true
    readonly property bool muted: node?.audio?.muted ?? false
    readonly property real level: node?.audio?.volume ?? 0
    readonly property string style: Theme.prefs.volStyle

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight
    opacity: muted ? 0.4 : 1

    Txt {
        id: label
        text: (chip.muted ? chip.mutedIcon : chip.icon)
              + (chip.style === "number" && !chip.muted ? "  " + Math.round(chip.level * 100) + "%" : "")
    }
    Rectangle { // "line": level under the icon, no extra width
        visible: chip.style === "line"
        anchors { top: label.bottom; topMargin: 1; horizontalCenter: label.horizontalCenter }
        width: 16; height: 3; radius: 1.5
        color: Theme.raised
        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, chip.level))
            height: parent.height; radius: 1.5
            color: chip.muted ? Theme.muted : Theme.accent
        }
    }
    MouseArea {
        anchors.fill: parent; anchors.margins: -6
        onClicked: if (chip.node?.audio) chip.node.audio.muted = !chip.muted
        onWheel: w => {
            if (chip.node?.audio)
                chip.node.audio.volume = Math.max(0, Math.min(1, chip.level + (w.angleDelta.y > 0 ? 0.05 : -0.05)))
        }
    }
}
