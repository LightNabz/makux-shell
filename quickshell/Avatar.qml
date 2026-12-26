import Quickshell
import Quickshell.Widgets
import QtQuick

ClippingRectangle {
    id: avatar
    implicitWidth: 112
    implicitHeight: 112
    radius: Theme.prefs.avatarShape === "circle" ? width / 2 : Theme.prefs.avatarShape === "soft" ? width / 4 : 2
    color: Theme.raised
    Txt { anchors.centerIn: parent; visible: picture.status !== Image.Ready; text: "\uf007"; font.pixelSize: avatar.width / 3; color: Theme.muted }
    Image {
        id: picture
        anchors.fill: parent
        source: "file://" + (Theme.prefs.avatar || Quickshell.env("HOME") + "/.face")
        sourceSize.width: 256
        fillMode: Image.PreserveAspectCrop
    }
}
