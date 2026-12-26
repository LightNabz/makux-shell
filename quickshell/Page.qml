import QtQuick
import QtQuick.Layouts

Flickable {
    id: page
    default property alias content: body.data
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    contentHeight: body.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    ColumnLayout { id: body; width: page.width; spacing: 8 }
    transform: Translate { id: shift }
    onVisibleChanged: if (visible) { contentY = 0; enter.restart() }
    ParallelAnimation {
        id: enter
        NumberAnimation { target: page; property: "opacity"; from: 0; to: 1; duration: Theme.slow }
        NumberAnimation { target: shift; property: "y"; from: 18; to: 0; duration: Theme.slow; easing.type: Easing.OutCubic }
    }
}
