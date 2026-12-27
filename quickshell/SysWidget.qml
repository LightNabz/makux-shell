import QtQuick

RetroWindow {
    id: root
    property int style: 0
    title: "SYSTEM"

    Column {
        spacing: 8 * root.s
        Repeater {
            model: [{ name: "CPU", value: Cpu.load }, { name: "RAM", value: Sys.ram }, { name: "DSK", value: Sys.disk }]
            Row {
                required property var modelData
                spacing: 8 * root.s
                Txt { width: 30 * root.s; text: parent.modelData.name; font.bold: true; font.pixelSize: 12 * root.s }
                Row {
                    id: meter
                    readonly property real value: parent.modelData.value
                    spacing: 2 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    Repeater {
                        model: root.style % 2 ? 10 : 20
                        Rectangle {
                            required property int index
                            readonly property int count: root.style % 2 ? 10 : 20
                            width: 7 * root.s; height: 14 * root.s
                            color: index < Math.round(meter.value * count) ? Theme.accent : Theme.containerHigh
                        }
                    }
                }
                Txt { width: 34 * root.s; text: Math.round(parent.modelData.value * 100) + "%"; font.pixelSize: 12 * root.s; horizontalAlignment: Text.AlignRight }
            }
        }
    }
}
