import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick

PanelWindow {
    id: cal
    property var bars: []
    property bool open: false
    property date month: new Date()
    property real center: 0 // screen x to sit under

    function toggle(s, x) {
        if (open && screen === s) { open = false; return }
        screen = s
        center = x
        month = new Date()
        open = true
    }
    function turn(d) { month = new Date(month.getFullYear(), month.getMonth() + d, 1) }
    function day(i) { // grid starts on Monday
        const first = new Date(month.getFullYear(), month.getMonth(), 1)
        return new Date(first.getFullYear(), first.getMonth(), 1 - (first.getDay() + 6) % 7 + i)
    }

    visible: open || sheet.reveal > 0 // stay mapped until the exit finishes
    anchors { top: Theme.barTop; bottom: !Theme.barTop; left: true }
    margins {
        left: screen ? Math.max(0, Math.min(screen.width - implicitWidth, center - implicitWidth / 2)) : 0
        top: 8; bottom: 8
    }
    implicitWidth: 268
    implicitHeight: 262
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "qs-calendar"
    HyprlandFocusGrab { windows: [cal, ...cal.bars]; active: cal.open; onCleared: cal.open = false }
    SystemClock { id: today; precision: SystemClock.Hours }

    Rectangle {
        id: sheet
        property real reveal: cal.open ? 1 : 0
        Behavior on reveal {
            NumberAnimation {
                duration: cal.open ? Theme.slow : Theme.quick
                easing.type: cal.open ? Easing.OutCubic : Easing.InCubic
            }
        }
        width: parent.width
        height: parent.height
        // grows out of the bar, whichever edge it is on
        transformOrigin: Theme.barTop ? Item.Top : Item.Bottom
        scale: 0.88 + 0.12 * reveal
        opacity: reveal
        transform: Translate { y: (Theme.barTop ? -14 : 14) * (1 - sheet.reveal) }
        radius: Theme.radius + 6
        color: Theme.bg
        border.color: Theme.raised
        border.width: 2
        MouseArea { anchors.fill: parent; onWheel: w => cal.turn(w.angleDelta.y > 0 ? -1 : 1) }

        Txt { x: 16; y: 14; text: Qt.formatDate(cal.month, "MMMM yyyy"); font.bold: true }
        Row {
            anchors { right: parent.right; rightMargin: 10; top: parent.top; topMargin: 8 }
            spacing: 6
            Tile { implicitWidth: 28; implicitHeight: 28; icon: "\uf053"; onClicked: cal.turn(-1) }
            Tile { implicitWidth: 28; implicitHeight: 28; icon: "\uf054"; onClicked: cal.turn(1) }
        }
        Grid {
            x: 11; y: 48
            columns: 7
            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                Txt { required property string modelData; width: 35; height: 22; text: modelData; color: Theme.accent; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter }
            }
            Repeater {
                model: 42
                Rectangle {
                    required property int index
                    readonly property date date: cal.day(index)
                    readonly property bool now: date.toDateString() === today.date.toDateString()
                    width: 35; height: 31
                    radius: Theme.radius
                    color: now ? Theme.cream : "transparent"
                    Txt {
                        anchors.centerIn: parent
                        text: parent.date.getDate()
                        color: parent.now ? Theme.ink : parent.date.getMonth() === cal.month.getMonth() ? Theme.cream : Theme.muted
                        opacity: parent.date.getMonth() === cal.month.getMonth() ? 1 : 0.5
                    }
                }
            }
        }
    }
}
