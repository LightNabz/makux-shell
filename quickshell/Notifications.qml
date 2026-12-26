import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick

PanelWindow {
    anchors { top: true; right: true }
    margins { top: 12; right: 12 }
    implicitWidth: 340
    implicitHeight: Math.max(1, stack.height)
    exclusiveZone: 0
    visible: server.trackedNotifications.values.length > 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-notify"

    NotificationServer {
        id: server
        bodySupported: true
        onNotification: n => {
            History.add(n)
            n.tracked = !Theme.prefs.dnd || n.urgency === NotificationUrgency.Critical
        }
    }

    Column {
        id: stack
        width: parent.width
        spacing: 8
        add: Transition {
            NumberAnimation { property: "x"; from: 60; to: 0; duration: Theme.slow; easing.type: Easing.OutCubic }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.slow }
        }
        move: Transition { NumberAnimation { properties: "x,y"; duration: Theme.slow; easing.type: Easing.OutCubic } }
        Repeater {
            model: server.trackedNotifications
            Rectangle {
                id: card
                required property var modelData
                width: stack.width
                height: content.height + 24
                radius: Theme.radius
                color: Theme.bg
                border.color: modelData.urgency === NotificationUrgency.Critical ? Theme.accent : Theme.raised
                Column {
                    id: content
                    x: 12; y: 12
                    width: parent.width - 24
                    spacing: 4
                    Txt { width: parent.width; text: card.modelData.summary; font.bold: true }
                    Txt {
                        width: parent.width
                        visible: text !== ""
                        text: card.modelData.body
                        color: Theme.muted
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                    }
                }
                MouseArea { anchors.fill: parent; onClicked: card.modelData.dismiss() }
                Timer {
                    interval: Theme.prefs.notifySeconds * 1000
                    running: card.modelData.urgency !== NotificationUrgency.Critical
                    onTriggered: card.modelData.expire()
                }
            }
        }
    }
}
