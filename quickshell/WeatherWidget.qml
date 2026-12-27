import QtQuick

Loader {
    id: root
    property real s: 1
    property int style: 0
    property string kind: "window"
    readonly property var now: Weather.now
    readonly property string kindOfSky: now ? Weather.kind(now.weather_code, now.is_day) : "cloud"
    readonly property string temp: now ? Math.round(now.temperature_2m) + "°" : "--°"
    // 0 full forecast, 1 the pill, 2 compact inside the window style
    sourceComponent: [framed, pill, compact][style % 3]

    Component {
        id: framed
        RetroWindow {
            title: (Weather.place || "WEATHER").toUpperCase(); s: root.s; kind: root.kind
            Column {
                spacing: 12 * root.s
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 18 * root.s
                    PixelArt { rows: Weather.icons[root.kindOfSky]; px: Math.max(2, Math.round(8 * root.s)); color: Theme.accent }
                    PixelNumber { anchors.verticalCenter: parent.verticalCenter; text: root.temp; px: Math.max(2, Math.round(9 * root.s)) }
                }
                Pill { anchors.horizontalCenter: parent.horizontalCenter; s: root.s; text: Weather.status || Weather.label(root.now?.weather_code ?? 2) }
                Row {
                    visible: root.now !== null
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 8 * root.s
                    Repeater {
                        model: Weather.days
                        Rectangle {
                            required property var modelData
                            width: 62 * root.s; height: 82 * root.s
                            radius: 14 * root.s
                            color: Theme.containerHigh
                            Column {
                                anchors.centerIn: parent
                                spacing: 6 * root.s
                                Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(new Date(parent.parent.modelData.date + "T12:00:00"), "ddd"); font.pixelSize: 11 * root.s }
                                PixelArt { anchors.horizontalCenter: parent.horizontalCenter; rows: Weather.icons[Weather.kind(parent.parent.modelData.code, true)]; px: Math.max(1, Math.round(3 * root.s)) }
                                Txt { anchors.horizontalCenter: parent.horizontalCenter; text: parent.parent.modelData.max + "° " + parent.parent.modelData.min + "°"; font.pixelSize: 11 * root.s }
                            }
                        }
                    }
                }
            }
        }
    }
    Component {
        id: pill
        Rectangle {
            width: row.width + 36 * root.s
            height: 64 * root.s
            radius: height / 2
            color: Theme.container
            border { width: 2; color: Theme.cream }
            Row {
                id: row
                anchors.centerIn: parent
                spacing: 14 * root.s
                PixelArt { anchors.verticalCenter: parent.verticalCenter; rows: Weather.icons[root.kindOfSky]; px: Math.max(1, Math.round(5 * root.s)); color: Theme.accent }
                PixelNumber { anchors.verticalCenter: parent.verticalCenter; text: root.temp; px: Math.max(2, Math.round(6 * root.s)) }
                Txt { anchors.verticalCenter: parent.verticalCenter; text: Weather.status || Weather.place; font.pixelSize: 12 * root.s }
            }
        }
    }
    Component {
        id: compact
        RetroWindow {
            title: (Weather.place || "WEATHER").toUpperCase(); s: root.s; kind: root.kind
            Row {
                spacing: 14 * root.s
                PixelArt { anchors.verticalCenter: parent.verticalCenter; rows: Weather.icons[root.kindOfSky]; px: Math.max(1, Math.round(5 * root.s)); color: Theme.accent }
                PixelNumber { anchors.verticalCenter: parent.verticalCenter; text: root.temp; shadow: root.kind === "none"; px: Math.max(2, Math.round(6 * root.s)) }
                Txt { anchors.verticalCenter: parent.verticalCenter; visible: Weather.status !== ""; text: Weather.status; font.pixelSize: 12 * root.s }
            }
        }
    }
}
