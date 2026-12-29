import qs.maki
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: view
    property string tab: "profile"
    property bool active: false // true while on screen
    readonly property string pictures: Quickshell.env("HOME") + "/Pictures"
    spacing: 10

    Tabs {
        options: [{ label: "Profile", value: "profile", icon: "\uf007" }, { label: "Look", value: "look", icon: "\uf1fc" },
                  { label: "Bar", value: "bar", icon: "\uf0c9" }, { label: "System", value: "system", icon: "\uf013" }]
        value: view.tab
        onPicked: v => view.tab = v
    }

    Page {
        visible: view.tab === "profile"
        Card {
            title: "IDENTITY"
            RowLayout {
                spacing: 12
                Avatar { implicitWidth: 80; implicitHeight: 80 }
                ColumnLayout {
                    spacing: 8
                    Field { key: "name"; hint: "Display name" }
                    Field { key: "tagline"; hint: "Tagline" }
                }
            }
            Chips {
                options: [{ label: "Circle", value: "circle" }, { label: "Soft", value: "soft" }, { label: "Pixel", value: "pixel" }]
                value: Theme.prefs.avatarShape
                onPicked: v => Theme.prefs.avatarShape = v
            }
        }
        ImageGrid {
            Layout.fillHeight: false; Layout.preferredHeight: 190
            dir: view.pictures + "/Avatars"
            live: view.active && view.tab === "profile"
            selected: Theme.prefs.avatar
            onPicked: path => Theme.prefs.avatar = path
        }
    }

    Page {
        visible: view.tab === "look"
        ImageGrid {
            Layout.fillHeight: false; Layout.preferredHeight: 162
            dir: view.pictures + "/Wallpapers"
            live: view.active && view.tab === "look"
            selected: Theme.wallpaper
            onPicked: path => Theme.setWallpaper(path)
        }
        Card {
            title: "DESKTOP"
            Chips {
                options: [{ label: "Edit widgets", value: "edit" }, { label: "Maki-chan", value: "maki" }]
                onPicked: v => v === "maki" ? Maki.editing = true : WidgetStore.editing = true
            }
        }
        Card {
            title: "MATERIAL YOU"
            Chips {
                options: [{ label: "Tonal", value: "scheme-tonal-spot" }, { label: "Content", value: "scheme-content" },
                          { label: "Expressive", value: "scheme-expressive" }, { label: "Neutral", value: "scheme-neutral" }]
                value: Theme.prefs.scheme
                onPicked: v => { Theme.prefs.scheme = v; Theme.prefs.accent = ""; Theme.setWallpaper(Theme.wallpaper) }
            }
            RowLayout {
                spacing: 8
                Txt { text: "Accent"; Layout.fillWidth: true }
                Repeater {
                    model: ["", "#d9a066", "#c4746e", "#98a869", "#7e9cb0", "#b193b8"]
                    Rectangle {
                        required property string modelData
                        implicitWidth: modelData ? 24 : 48
                        implicitHeight: 24
                        radius: Theme.radius
                        color: modelData || Theme.raised
                        border.width: Theme.prefs.accent === modelData ? 2 : 0
                        border.color: Theme.cream
                        Txt { anchors.centerIn: parent; visible: !parent.modelData; text: "auto"; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: Theme.prefs.accent = parent.modelData }
                    }
                }
            }
        }
        Card {
            title: "SHAPE AND SURFACE"
            Stepper { label: "Corner radius"; key: "radius"; min: 0; max: 14; step: 2 }
            Toggle { label: "Tinted surfaces"; key: "tint" }
            Toggle { label: "Crisp pixel wallpaper"; key: "crisp" }
        }
    }

    Page {
        visible: view.tab === "bar"
        Card {
            title: "POSITION"
            Chips {
                options: [{ label: "Bottom", value: "bottom" }, { label: "Top", value: "top" }]
                value: Theme.prefs.barPosition
                onPicked: v => Theme.prefs.barPosition = v
            }
        }
        Card {
            title: "STYLE"
            Chips {
                options: [{ label: "Attached", value: "attached" }, { label: "Floating", value: "floating" }, { label: "Islands", value: "islands" }]
                value: Theme.prefs.barStyle
                onPicked: v => Theme.prefs.barStyle = v
            }
        }
        Card {
            title: "LAYOUT"
            BarLayout { Layout.fillWidth: true }
        }
        Card {
            title: "WORKSPACES"
            Chips {
                options: [{ label: "Dots", value: "dots" }, { label: "Numbers", value: "numbers" }]
                value: Theme.prefs.wsStyle
                onPicked: v => Theme.prefs.wsStyle = v
            }
            Stepper { label: "Count"; key: "wsCount"; min: 3; max: 10; step: 1 }
        }
        Card {
            title: "SIZE"
            Stepper { label: "Bar height"; key: "barHeight"; min: 28; max: 48; step: 2 }
            Stepper { label: "Side gap"; key: "barInset"; min: 0; max: 300; step: 20 }
        }
        StickerSettings { live: view.active && view.tab === "bar" }
        Card {
            title: "VOLUME LEVEL"
            Chips {
                options: [{ label: "Percent", value: "number" }, { label: "Line", value: "line" }, { label: "Icon only", value: "none" }]
                value: Theme.prefs.volStyle
                onPicked: v => Theme.prefs.volStyle = v
            }
        }
        Card {
            title: "BATTERY LEVEL"
            Chips {
                options: [{ label: "Percent", value: "number" }, { label: "Line", value: "line" }, { label: "Icon only", value: "none" }]
                value: Theme.prefs.batStyle
                onPicked: v => Theme.prefs.batStyle = v
            }
        }
        Card {
            title: "CONTENTS"
            Toggle { label: "24-hour clock"; key: "clock24" }
            Toggle { label: "Date next to clock"; key: "barDate" }
            Toggle { label: "Media in island"; key: "barMedia" }
        }
    }

    Page {
        visible: view.tab === "system"
        Card {
            title: "SOUND"
            Volume { label: "Speaker"; node: Pipewire.defaultAudioSink }
            Volume { label: "Mic"; node: Pipewire.defaultAudioSource }
        }
        Card {
            title: "NIGHT LIGHT"
            Toggle { label: "Warm colors"; key: "nightLight" }
            Chips {
                options: [{ label: "Mild", value: 5000 }, { label: "Warm", value: 4000 }, { label: "Amber", value: 3000 }]
                value: Theme.prefs.nightTemp
                onPicked: v => Theme.prefs.nightTemp = v
            }
        }
        Card {
            title: "NOTIFICATIONS"
            Toggle { label: "Do not disturb"; key: "dnd" }
            Txt { text: "Notification stays for" }
            Chips {
                options: [{ label: "3 s", value: 3 }, { label: "5 s", value: 5 }, { label: "10 s", value: 10 }]
                value: Theme.prefs.notifySeconds
                onPicked: v => Theme.prefs.notifySeconds = v
            }
        }
        HoldButton { Layout.fillWidth: true; label: "Hold to reset settings"; onConfirmed: Theme.reset() }
    }
}
